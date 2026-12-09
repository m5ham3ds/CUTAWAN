package com.m5ham3ds.cutawan_mobile

import android.content.Context
import androidx.annotation.Keep
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

@Keep
object NativeRenderStore {
    private const val ROOT = "cutawan_renders"

    fun requestFile(context: Context, renderId: String): File {
        require(renderId.matches(Regex("^[a-f0-9-]{36}$"))) { "Render identity is invalid." }
        return File(File(context.filesDir, "$ROOT/requests"), "$renderId.json")
    }

    fun completionFile(context: Context, renderKey: String): File {
        validateKey(renderKey)
        return File(File(context.filesDir, "$ROOT/completed"), "$renderKey.json")
    }

    fun keyFile(context: Context, renderKey: String): File {
        validateKey(renderKey)
        return File(File(context.filesDir, "$ROOT/keys"), "$renderKey.txt")
    }

    fun uniqueWorkName(renderKey: String): String {
        validateKey(renderKey)
        return "cutawan-render-$renderKey"
    }

    fun writeRequest(context: Context, renderId: String, request: Map<String, Any?>) {
        writeJsonAtomic(requestFile(context, renderId), JSONObject(request))
    }

    fun readRequest(context: Context, renderId: String): Map<String, Any?> {
        require(renderId.matches(Regex("^[a-f0-9-]{36}$"))) { "Render identity is invalid." }
        val file = requestFile(context, renderId)
        if (!file.isFile) throw IllegalStateException("The persisted render request is missing.")
        return JSONObject(file.readText()).toMap()
    }

    fun writeCompletion(
        context: Context,
        renderKey: String,
        renderId: String,
        projectId: String,
        result: Map<String, Any>
    ) {
        val payload = JSONObject(result)
            .put("renderId", renderId)
            .put("renderKey", renderKey)
            .put("projectId", projectId)
            .put("completedAtUtcMs", System.currentTimeMillis())
        writeJsonAtomic(completionFile(context, renderKey), payload)
    }

    fun hasPendingCompletionForProject(context: Context, projectId: String): Boolean {
        val directory = File(File(context.filesDir, ROOT), "completed")
        val files = directory.listFiles() ?: return false
        return files.any { file ->
            if (!file.isFile || file.extension != "json") {
                false
            } else {
                try {
                    JSONObject(file.readText()).optString("projectId") == projectId
                } catch (_: Exception) {
                    false
                }
            }
        }
    }

    fun readCompletion(context: Context, renderKey: String): Map<String, Any?>? {
        val file = completionFile(context, renderKey)
        if (!file.isFile) return null
        return JSONObject(file.readText()).toMap()
    }

    fun decodeJson(value: String): Map<String, Any?> = JSONObject(value).toMap()

    fun acknowledgeCompletion(
        context: Context,
        renderKey: String,
        expectedSha256: String
    ): Boolean {
        val payload = readCompletion(context, renderKey) ?: return false
        if (payload["sha256"] != expectedSha256) return false
        completionFile(context, renderKey).delete()
        keyFile(context, renderKey).delete()
        val renderId = payload["renderId"] as? String
        if (!renderId.isNullOrBlank()) requestFile(context, renderId).delete()
        return true
    }

    fun writeKey(context: Context, renderKey: String, renderId: String) {
        writeTextAtomic(keyFile(context, renderKey), renderId)
    }

    fun readKey(context: Context, renderKey: String): String? {
        val file = keyFile(context, renderKey)
        return if (file.isFile) file.readText().trim().takeIf { it.isNotEmpty() } else null
    }

    fun cleanFailedRequest(context: Context, renderKey: String, renderId: String) {
        keyFile(context, renderKey).delete()
        requestFile(context, renderId).delete()
        completionFile(context, renderKey).delete()
    }

    private fun validateKey(value: String) {
        require(value.matches(Regex("^[a-f0-9]{64}$"))) {
            "Render key must be a SHA-256 fingerprint."
        }
    }

    private fun writeJsonAtomic(target: File, value: JSONObject) {
        val temp = File(target.parentFile ?: throw IllegalStateException("Render storage directory is missing."), target.name + ".tmp")
        val parent = target.parentFile ?: throw IllegalStateException("Render storage directory is missing.")
        if (!parent.exists() && !parent.mkdirs()) {
            throw IllegalStateException("Could not create durable render storage.")
        }
        temp.writeText(value.toString())
        if (target.exists() && !target.delete()) {
            throw IllegalStateException("Could not replace durable render state.")
        }
        if (!temp.renameTo(target)) {
            temp.delete()
            throw IllegalStateException("Could not commit durable render state.")
        }
    }

    private fun writeTextAtomic(target: File, value: String) {
        val temp = File(target.parentFile ?: throw IllegalStateException("Render storage directory is missing."), target.name + ".tmp")
        val parent = target.parentFile ?: throw IllegalStateException("Render storage directory is missing.")
        if (!parent.exists() && !parent.mkdirs()) {
            throw IllegalStateException("Could not create durable render storage.")
        }
        temp.writeText(value)
        if (target.exists() && !target.delete()) {
            throw IllegalStateException("Could not replace durable render identity.")
        }
        if (!temp.renameTo(target)) {
            temp.delete()
            throw IllegalStateException("Could not commit durable render identity.")
        }
    }

    private fun JSONObject.toMap(): Map<String, Any?> {
        val result = linkedMapOf<String, Any?>()
        val keys = keys()
        while (keys.hasNext()) {
            val key = keys.next()
            result[key] = toPlainValue(opt(key))
        }
        return result
    }

    private fun toPlainValue(value: Any?): Any? = when (value) {
        JSONObject.NULL -> null
        is JSONObject -> value.toMap()
        is JSONArray -> (0 until value.length()).map { toPlainValue(value.opt(it)) }
        else -> value
    }
}

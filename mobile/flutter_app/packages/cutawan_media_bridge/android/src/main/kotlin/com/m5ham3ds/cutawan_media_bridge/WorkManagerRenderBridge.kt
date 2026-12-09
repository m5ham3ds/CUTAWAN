package com.m5ham3ds.cutawan_media_bridge

import android.content.Context
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.StatFs
import android.os.SystemClock
import android.provider.MediaStore
import androidx.work.Data
import androidx.work.ExistingWorkPolicy
import androidx.work.ListenableWorker
import androidx.work.OneTimeWorkRequest
import androidx.work.WorkInfo
import androidx.work.WorkManager
import com.m5ham3ds.cutawan_mobile.NativeRenderStore
import java.io.File
import java.io.FileInputStream
import java.security.MessageDigest
import java.util.UUID
import java.util.concurrent.Executor
import java.util.concurrent.TimeUnit

/**
 * Process-independent Media3 render/export operations. This plugin is registered
 * in both the foreground Flutter engine and WorkManager's headless Flutter engine.
 */
class WorkManagerRenderBridge(
    private val context: Context,
    private val ioExecutor: Executor,
    private val mainHandler: Handler
) {
    private data class OwnedExportTarget(val uri: Uri, val file: File?)
    private val mainExecutor = Executor { command -> mainHandler.post(command) }

    fun handle(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ): Boolean {
        when (call.method) {
            "getAvailableStorageBytes" -> {
                try {
                    reply.success(StatFs(context.filesDir.absolutePath).availableBytes)
                } catch (error: Exception) {
                    reply.error("STORAGE_QUERY_FAILED", error.message, null)
                }
            }
            "startRender" -> startRender(call, reply)
            "getRenderProgress" -> getRenderProgress(call, reply)
            "cancelRender" -> cancelRender(call, reply)
            "cancelBackgroundRenderForProject" -> cancelBackgroundRenderForProject(call, reply)
            "releaseRender" -> reply.success(true)
            "getCompletedRender" -> getCompletedRender(call, reply)
            "acknowledgeCompletedRender" -> acknowledgeCompletedRender(call, reply)
            "hasActiveBackgroundRender" -> hasActiveBackgroundRender(call, reply)
            "verifyExport" -> verifyExport(call, reply)
            "deleteExport" -> deleteExport(call, reply)
            else -> return false
        }
        return true
    }

    private fun startRender(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val raw = call.arguments as? Map<*, *>
        if (raw == null) {
            reply.error("INVALID_RENDER", "Render arguments are missing.", null)
            return
        }
        val request = linkedMapOf<String, Any?>()
        for ((key, value) in raw) {
            val name = key as? String
            if (name == null) {
                reply.error("INVALID_RENDER", "Render argument names must be strings.", null)
                return
            }
            request[name] = value
        }
        val renderKey = request["renderKey"] as? String
        if (renderKey == null || !renderKey.matches(Regex("^[a-f0-9]{64}$"))) {
            reply.error("INVALID_RENDER_KEY", "A SHA-256 render fingerprint is required.", null)
            return
        }
        val projectId = request["projectId"] as? String
        if (projectId.isNullOrBlank() || !projectId.matches(Regex("^[A-Za-z0-9_-]{1,160}$"))) {
            reply.error("INVALID_PROJECT_ID", "A valid project identity is required for background rendering.", null)
            return
        }

        val workManager = WorkManager.getInstance(context)
        ioExecutor.execute {
            try {
                val completed = NativeRenderStore.readCompletion(context, renderKey)
                if (completed != null) {
                    val existingId = completed["renderId"] as? String
                        ?: throw IllegalStateException("Completed render has no identity.")
                    mainHandler.post { reply.success(mapOf("renderId" to existingId)) }
                    return@execute
                }

                val previousId = NativeRenderStore.readKey(context, renderKey)
                if (previousId != null) {
                    val previousWork = workManager.getWorkInfoById(UUID.fromString(previousId))
                        .get(20, TimeUnit.SECONDS)
                    if (previousWork != null && previousWork.state in setOf(
                            WorkInfo.State.RUNNING,
                            WorkInfo.State.ENQUEUED,
                            WorkInfo.State.BLOCKED,
                            WorkInfo.State.SUCCEEDED
                        )
                    ) {
                        mainHandler.post { reply.success(mapOf("renderId" to previousId)) }
                        return@execute
                    }
                    NativeRenderStore.cleanFailedRequest(context, renderKey, previousId)
                }

                val renderId = UUID.randomUUID()
                NativeRenderStore.writeRequest(context, renderId.toString(), request)
                NativeRenderStore.writeKey(context, renderKey, renderId.toString())
                val workerClass = Class.forName("com.m5ham3ds.cutawan_mobile.NativeRenderWorker")
                    .asSubclass(ListenableWorker::class.java)
                val workRequest = OneTimeWorkRequest.Builder(workerClass)
                    .setId(renderId)
                    .setInputData(
                        Data.Builder()
                            .putString("renderId", renderId.toString())
                            .putString("renderKey", renderKey)
                            .putString("projectId", projectId)
                            .build()
                    )
                    .addTag("cutawan-video-render")
                    .addTag("cutawan-project-$projectId")
                    .addTag("cutawan-render-key-$renderKey")
                    .build()
                workManager.enqueueUniqueWork(
                    NativeRenderStore.uniqueWorkName(renderKey),
                    ExistingWorkPolicy.APPEND_OR_REPLACE,
                    workRequest
                ).result.get(20, TimeUnit.SECONDS)
                mainHandler.post { reply.success(mapOf("renderId" to renderId.toString())) }
            } catch (error: Exception) {
                mainHandler.post {
                    reply.error(
                        "RENDER_START_FAILED",
                        error.message ?: "Could not queue the background render.",
                        null
                    )
                }
            }
        }
    }

    private fun getRenderProgress(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val rawId = call.argument<String>("renderId")
        val renderId = try {
            UUID.fromString(rawId ?: throw IllegalArgumentException("Render identity is missing."))
        } catch (error: Exception) {
            reply.error("INVALID_RENDER_ID", error.message, rawId)
            return
        }
        val future = WorkManager.getInstance(context).getWorkInfoById(renderId)
        future.addListener({
            try {
                val info = future.get()
                    ?: throw IllegalStateException("The background render record was not found.")
                val state = when (info.state) {
                    WorkInfo.State.ENQUEUED, WorkInfo.State.BLOCKED -> "queued"
                    WorkInfo.State.RUNNING -> "running"
                    WorkInfo.State.SUCCEEDED -> "completed"
                    WorkInfo.State.CANCELLED -> "cancelled"
                    WorkInfo.State.FAILED -> "failed"
                }
                val resultJson = info.outputData.getString("resultJson")
                val output = if (!resultJson.isNullOrBlank()) {
                    NativeRenderStore.decodeJson(resultJson)
                } else {
                    emptyMap<String, Any?>()
                }
                val payload = if (state == "completed" && output.isEmpty()) {
                    val keyTag = info.tags.firstOrNull { it.startsWith("cutawan-render-key-") }
                    if (keyTag == null) output
                    else NativeRenderStore.readCompletion(
                        context,
                        keyTag.removePrefix("cutawan-render-key-")
                    ) ?: output
                } else {
                    output
                }
                val progress = if (state == "completed") 100 else
                    info.progress.getInt("progress", 0).coerceIn(0, 99)
                val error = info.outputData.getString("error") ?: ""
                reply.success(
                    mapOf(
                        "renderId" to renderId.toString(),
                        "status" to state,
                        "progress" to progress,
                        "error" to error,
                        "result" to payload
                    )
                )
            } catch (error: Exception) {
                reply.error("RENDER_STATUS_FAILED", error.message, rawId)
            }
        }, mainExecutor)
    }

    private fun cancelRender(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val rawId = call.argument<String>("renderId")
        val renderId = try {
            UUID.fromString(rawId ?: throw IllegalArgumentException("Render identity is missing."))
        } catch (error: Exception) {
            reply.error("INVALID_RENDER_ID", error.message, rawId)
            return
        }
        ioExecutor.execute {
            try {
                WorkManager.getInstance(context).cancelWorkById(renderId).result.get(20, TimeUnit.SECONDS)
                mainHandler.post { reply.success(true) }
            } catch (error: Exception) {
                mainHandler.post { reply.error("RENDER_CANCEL_FAILED", error.message, rawId) }
            }
        }
    }

    private fun cancelBackgroundRenderForProject(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val projectId = call.argument<String>("projectId")
        if (projectId.isNullOrBlank() || !projectId.matches(Regex("^[A-Za-z0-9_-]{1,160}$"))) {
            reply.error("INVALID_PROJECT_ID", "A valid project identity is required.", null)
            return
        }
        ioExecutor.execute {
            try {
                WorkManager.getInstance(context)
                    .cancelAllWorkByTag("cutawan-project-$projectId")
                    .result.get(30, TimeUnit.SECONDS)
                mainHandler.post { reply.success(true) }
            } catch (error: Exception) {
                mainHandler.post {
                    reply.error("BACKGROUND_RENDER_CANCEL_FAILED", error.message, projectId)
                }
            }
        }
    }

    private fun getCompletedRender(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val renderKey = call.argument<String>("renderKey")
        if (renderKey.isNullOrBlank() || !renderKey.matches(Regex("^[a-f0-9]{64}$"))) {
            reply.error("INVALID_RENDER_KEY", "A SHA-256 render fingerprint is required.", null)
            return
        }
        ioExecutor.execute {
            try {
                val payload = NativeRenderStore.readCompletion(context, renderKey)
                if (payload == null) {
                    mainHandler.post { reply.success(null) }
                } else {
                    val id = payload["renderId"] as? String
                        ?: throw IllegalStateException("Completed render has no identity.")
                    mainHandler.post {
                        reply.success(mapOf("renderId" to id, "result" to payload))
                    }
                }
            } catch (error: Exception) {
                mainHandler.post { reply.error("COMPLETED_RENDER_READ_FAILED", error.message, null) }
            }
        }
    }

    private fun acknowledgeCompletedRender(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val renderKey = call.argument<String>("renderKey")
        val sha = call.argument<String>("sha256")
        if (renderKey.isNullOrBlank() || sha.isNullOrBlank() ||
            !renderKey.matches(Regex("^[a-f0-9]{64}$")) ||
            !sha.matches(Regex("^[a-f0-9]{64}$"))
        ) {
            reply.error("INVALID_RENDER_ACK", "Render fingerprint and SHA-256 are required.", null)
            return
        }
        ioExecutor.execute {
            val value = try {
                NativeRenderStore.acknowledgeCompletion(context, renderKey, sha)
            } catch (_: Exception) {
                false
            }
            mainHandler.post { reply.success(value) }
        }
    }

    private fun hasActiveBackgroundRender(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val projectId = call.argument<String>("projectId")
        if (projectId.isNullOrBlank() || !projectId.matches(Regex("^[A-Za-z0-9_-]{1,160}$"))) {
            reply.error("INVALID_PROJECT_ID", "A valid project identity is required.", null)
            return
        }
        val future = WorkManager.getInstance(context).getWorkInfosByTag("cutawan-project-$projectId")
        future.addListener({
            try {
                val active = future.get().any { info ->
                    when (info.state) {
                        WorkInfo.State.RUNNING, WorkInfo.State.ENQUEUED, WorkInfo.State.BLOCKED -> true
                        WorkInfo.State.SUCCEEDED ->
                            NativeRenderStore.hasPendingCompletionForProject(context, projectId)
                        WorkInfo.State.CANCELLED, WorkInfo.State.FAILED -> false
                    }
                }
                reply.success(active)
            } catch (error: Exception) {
                reply.error("BACKGROUND_RENDER_LOOKUP_FAILED", error.message, projectId)
            }
        }, mainExecutor)
    }

    private fun verifyExport(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val rawUri = call.argument<String>("outputUri")
        val expectedHash = call.argument<String>("sha256")
        val expectedSize = call.argument<Number>("sizeBytes")?.toLong()
        val expectedDuration = call.argument<Number>("durationMs")?.toLong()
        val expectedWidth = call.argument<Number>("width")?.toInt()
        val expectedHeight = call.argument<Number>("height")?.toInt()
        if (rawUri.isNullOrBlank() || expectedHash.isNullOrBlank() ||
            !expectedHash.matches(Regex("^[a-f0-9]{64}$")) ||
            expectedSize == null || expectedDuration == null ||
            expectedWidth == null || expectedHeight == null
        ) {
            reply.error("INVALID_EXPORT_RECORD", "Export verification metadata is incomplete.", null)
            return
        }
        ioExecutor.execute {
            try {
                val target = resolveOwnedExportTarget(rawUri)
                val input = if (target.file != null) {
                    FileInputStream(target.file)
                } else {
                    context.contentResolver.openInputStream(target.uri)
                        ?: throw IllegalStateException("Export content is no longer readable.")
                }
                val digest = MessageDigest.getInstance("SHA-256")
                var size = 0L
                input.use { stream ->
                    val buffer = ByteArray(1024 * 1024)
                    while (true) {
                        if (Thread.currentThread().isInterrupted) {
                            throw InterruptedException("Export verification was interrupted.")
                        }
                        val count = stream.read(buffer)
                        if (count < 0) break
                        if (count > 0) {
                            digest.update(buffer, 0, count)
                            size += count.toLong()
                        }
                    }
                }
                val actualHash = digest.digest().joinToString("") { "%02x".format(it) }
                val retriever = MediaMetadataRetriever()
                var duration = -1L
                var width = -1
                var height = -1
                try {
                    if (target.file != null) retriever.setDataSource(target.file.absolutePath)
                    else retriever.setDataSource(context, target.uri)
                    duration = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)?.toLongOrNull() ?: -1L
                    width = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)?.toIntOrNull() ?: -1
                    height = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)?.toIntOrNull() ?: -1
                } finally {
                    try { retriever.release() } catch (_: Exception) { }
                }
                val tracks = readTrackPresence(target)
                val decode = decodeMediaFully(target)
                val valid = actualHash == expectedHash &&
                    size == expectedSize &&
                    duration == expectedDuration &&
                    width == expectedWidth &&
                    height == expectedHeight &&
                    size >= 2048L &&
                    tracks.first &&
                    decode.video > 0L &&
                    decode.hasAudio == tracks.second &&
                    (!tracks.second || decode.audio > 0L)
                val value = mapOf(
                    "valid" to valid,
                    "sha256" to actualHash,
                    "sizeBytes" to size,
                    "durationMs" to duration,
                    "width" to width,
                    "height" to height,
                    "hasVideo" to tracks.first,
                    "hasAudio" to tracks.second,
                    "fullyDecodeValidated" to valid,
                    "decodedVideoBuffers" to decode.video,
                    "decodedAudioBuffers" to decode.audio
                )
                mainHandler.post { reply.success(value) }
            } catch (error: Exception) {
                mainHandler.post {
                    reply.success(mapOf("valid" to false, "error" to (error.message ?: "Export verification failed.")))
                }
            }
        }
    }

    private fun deleteExport(
        call: io.flutter.plugin.common.MethodCall,
        reply: io.flutter.plugin.common.MethodChannel.Result
    ) {
        val rawUri = call.argument<String>("outputUri")
        if (rawUri.isNullOrBlank()) {
            reply.error("INVALID_EXPORT_URI", "An exported video URI is required.", null)
            return
        }
        ioExecutor.execute {
            try {
                val target = resolveOwnedExportTarget(rawUri)
                val deleted = if (target.file != null) {
                    target.file.exists() && target.file.delete()
                } else {
                    context.contentResolver.delete(target.uri, null, null) > 0
                }
                mainHandler.post { reply.success(deleted) }
            } catch (error: Exception) {
                mainHandler.post { reply.error("EXPORT_DELETE_FAILED", error.message, rawUri) }
            }
        }
    }

    private fun resolveOwnedExportTarget(rawUri: String): OwnedExportTarget {
        val parsed = Uri.parse(rawUri)
        return when (parsed.scheme) {
            "content" -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q ||
                    parsed.authority != MediaStore.AUTHORITY
                ) {
                    throw SecurityException("Export URI is not owned by Android MediaStore.")
                }
                val cursor = context.contentResolver.query(
                    parsed,
                    arrayOf(
                        MediaStore.MediaColumns.RELATIVE_PATH,
                        MediaStore.MediaColumns.IS_PENDING,
                        MediaStore.MediaColumns.MIME_TYPE,
                        MediaStore.MediaColumns.DISPLAY_NAME,
                        MediaStore.MediaColumns.OWNER_PACKAGE_NAME
                    ),
                    null,
                    null,
                    null
                ) ?: throw IllegalStateException("Export is no longer available in MediaStore.")
                val owned = cursor.use {
                    if (!it.moveToFirst()) false
                    else {
                        val path = it.getString(it.getColumnIndexOrThrow(MediaStore.MediaColumns.RELATIVE_PATH))
                        val pending = it.getInt(it.getColumnIndexOrThrow(MediaStore.MediaColumns.IS_PENDING))
                        val mime = it.getString(it.getColumnIndexOrThrow(MediaStore.MediaColumns.MIME_TYPE))
                        val name = it.getString(it.getColumnIndexOrThrow(MediaStore.MediaColumns.DISPLAY_NAME))
                        val owner = it.getString(it.getColumnIndexOrThrow(MediaStore.MediaColumns.OWNER_PACKAGE_NAME))
                        path?.startsWith(Environment.DIRECTORY_MOVIES + "/CUTAWAN/") == true &&
                            pending == 0 &&
                            mime == "video/mp4" &&
                            name?.endsWith(".mp4", ignoreCase = true) == true &&
                            owner == context.packageName
                    }
                }
                if (!owned) throw SecurityException("Export URI is not a published CUTAWAN MP4.")
                OwnedExportTarget(parsed, null)
            }
            "file" -> {
                val file = File(parsed.path ?: "").canonicalFile
                val directory = File(
                    context.getExternalFilesDir(Environment.DIRECTORY_MOVIES) ?: context.filesDir,
                    "CUTAWAN"
                ).canonicalFile
                if (!file.isFile ||
                    !file.path.startsWith(directory.path + File.separator) ||
                    !file.name.endsWith(".mp4", ignoreCase = true)
                ) {
                    throw SecurityException("Export file is outside CUTAWAN's app-owned export folder.")
                }
                OwnedExportTarget(parsed, file)
            }
            else -> throw IllegalArgumentException("Unsupported exported video URI scheme.")
        }
    }

    private fun readTrackPresence(target: OwnedExportTarget): Pair<Boolean, Boolean> {
        val extractor = MediaExtractor()
        var hasVideo = false
        var hasAudio = false
        try {
            if (target.file != null) extractor.setDataSource(target.file.absolutePath)
            else extractor.setDataSource(context, target.uri, null)
            for (index in 0 until extractor.trackCount) {
                val mime = extractor.getTrackFormat(index).getString(MediaFormat.KEY_MIME) ?: continue
                if (mime.startsWith("video/")) hasVideo = true
                if (mime.startsWith("audio/")) hasAudio = true
            }
        } finally {
            try { extractor.release() } catch (_: Exception) { }
        }
        return Pair(hasVideo, hasAudio)
    }

    private data class DecodeSummary(
        val audio: Long,
        val video: Long,
        val hasAudio: Boolean
    )

    private fun decodeMediaFully(target: OwnedExportTarget): DecodeSummary {
        val metadata = MediaExtractor()
        val videos = mutableListOf<Int>()
        val audios = mutableListOf<Int>()
        try {
            if (target.file != null) metadata.setDataSource(target.file.absolutePath)
            else metadata.setDataSource(context, target.uri, null)
            for (index in 0 until metadata.trackCount) {
                val mime = metadata.getTrackFormat(index).getString(MediaFormat.KEY_MIME) ?: continue
                if (mime.startsWith("video/")) videos.add(index)
                if (mime.startsWith("audio/")) audios.add(index)
            }
        } finally {
            try { metadata.release() } catch (_: Exception) { }
        }
        if (videos.isEmpty()) throw IllegalStateException("Media contains no video track.")
        var videoBuffers = 0L
        var audioBuffers = 0L
        for (index in videos) videoBuffers += decodeTrackFully(target, index)
        for (index in audios) audioBuffers += decodeTrackFully(target, index)
        return DecodeSummary(audioBuffers, videoBuffers, audios.isNotEmpty())
    }

    private fun decodeTrackFully(target: OwnedExportTarget, trackIndex: Int): Long {
        val extractor = MediaExtractor()
        var decoder: MediaCodec? = null
        try {
            if (target.file != null) extractor.setDataSource(target.file.absolutePath)
            else extractor.setDataSource(context, target.uri, null)
            if (trackIndex !in 0 until extractor.trackCount) {
                throw IllegalArgumentException("Media track index is invalid.")
            }
            val format = extractor.getTrackFormat(trackIndex)
            val mime = format.getString(MediaFormat.KEY_MIME)
                ?: throw IllegalStateException("Media codec MIME is missing.")
            extractor.selectTrack(trackIndex)
            val codec = MediaCodec.createDecoderByType(mime)
            decoder = codec
            codec.configure(format, null, null, 0)
            codec.start()
            val info = MediaCodec.BufferInfo()
            var inputEnded = false
            var outputEnded = false
            var count = 0L
            var bytes = 0L
            val deadline = SystemClock.elapsedRealtime() + 30L * 60L * 1000L
            while (!outputEnded) {
                if (Thread.currentThread().isInterrupted) {
                    throw InterruptedException("Media decode was interrupted.")
                }
                if (SystemClock.elapsedRealtime() > deadline) {
                    throw IllegalStateException("Full media decode exceeded 30 minutes.")
                }
                if (!inputEnded) {
                    val inputIndex = codec.dequeueInputBuffer(10_000)
                    if (inputIndex >= 0) {
                        val buffer = codec.getInputBuffer(inputIndex)
                            ?: throw IllegalStateException("Decoder input buffer is unavailable.")
                        buffer.clear()
                        val sampleSize = extractor.readSampleData(buffer, 0)
                        if (sampleSize < 0) {
                            codec.queueInputBuffer(inputIndex, 0, 0, 0L, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
                            inputEnded = true
                        } else {
                            codec.queueInputBuffer(
                                inputIndex, 0, sampleSize,
                                extractor.sampleTime.coerceAtLeast(0L), extractor.sampleFlags
                            )
                            extractor.advance()
                        }
                    }
                }
                val outputIndex = codec.dequeueOutputBuffer(info, 10_000)
                if (outputIndex >= 0) {
                    if (info.size > 0) {
                        count++
                        bytes += info.size.toLong()
                    }
                    val eos = (info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0
                    codec.releaseOutputBuffer(outputIndex, false)
                    if (eos) outputEnded = true
                }
            }
            if (count <= 0L || bytes <= 0L) {
                throw IllegalStateException("Media decoder reached EOS without decoded output.")
            }
            return count
        } finally {
            decoder?.let { codec ->
                try { codec.stop() } catch (_: Exception) { }
                try { codec.release() } catch (_: Exception) { }
            }
            try { extractor.release() } catch (_: Exception) { }
        }
    }
}

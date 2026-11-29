package com.m5ham3ds.cutawan_mobile

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.work.Data
import androidx.work.ForegroundInfo
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.security.MessageDigest
import java.util.Locale
import java.util.concurrent.TimeUnit

/**
 * Durable model download worker. It is intentionally limited to the two
 * checksum-pinned model assets that CUTAWAN currently exposes in the UI.
 */
class ModelDownloadWorker(
    context: Context,
    parameters: WorkerParameters
) : Worker(context, parameters) {

    override fun doWork(): Result {
        val modelId = inputData.getString(KEY_MODEL_ID)
            ?: return Result.failure(errorData("Model identity is missing."))
        val displayName = inputData.getString(KEY_DISPLAY_NAME)
            ?: return Result.failure(errorData("Model display name is missing."))
        val rawUrl = inputData.getString(KEY_URL)
            ?: return Result.failure(errorData("Model URL is missing."))
        val rawTargetPath = inputData.getString(KEY_TARGET_PATH)
            ?: return Result.failure(errorData("Model target path is missing."))
        val expectedBytes = inputData.getLong(KEY_EXPECTED_BYTES, -1L)
        val expectedSha256 = inputData.getString(KEY_EXPECTED_SHA256)?.lowercase(Locale.ROOT)
            ?: return Result.failure(errorData("Model SHA-256 is missing."))

        if (modelId !in SUPPORTED_MODEL_IDS) {
            return Result.failure(errorData("The requested model is not in the approved download catalog."))
        }
        if (displayName.isBlank() || displayName.length > 100 ||
            expectedBytes !in MIN_MODEL_BYTES..MAX_MODEL_BYTES ||
            !expectedSha256.matches(Regex("^[a-f0-9]{64}$"))
        ) {
            return Result.failure(errorData("The model download manifest is invalid."))
        }

        val initialUri = try {
            URL(rawUrl)
        } catch (error: Exception) {
            return Result.failure(errorData("The model URL is invalid."))
        }
        if (initialUri.protocol != "https" ||
            initialUri.host.lowercase(Locale.ROOT) != "huggingface.co" ||
            initialUri.userInfo != null
        ) {
            return Result.failure(errorData("Model downloads must start at the approved HTTPS Hugging Face host."))
        }

        val target = try {
            File(rawTargetPath).canonicalFile
        } catch (error: Exception) {
            return Result.failure(errorData("The model target path is invalid."))
        }
        val appFilesRoot = try {
            applicationContext.filesDir.canonicalFile
        } catch (error: Exception) {
            return Result.failure(errorData("The app-private model directory is unavailable."))
        }
        val rootPrefix = appFilesRoot.path.trimEnd(File.separatorChar) + File.separator
        if (!target.path.startsWith(rootPrefix) ||
            target.name.endsWith(".part", ignoreCase = true) ||
            target.name.contains(File.separator) ||
            !(target.name.endsWith(".bin", ignoreCase = true) ||
                target.name.endsWith(".gguf", ignoreCase = true))
        ) {
            return Result.failure(errorData("The model target must be a model file inside app-private storage."))
        }

        val parent = target.parentFile
            ?: return Result.failure(errorData("The model target directory is missing."))
        if (!parent.exists() && !parent.mkdirs()) {
            return Result.failure(errorData("Could not create the model storage directory."))
        }
        val partial = File(parent, target.name + ".part")

        val pinnedManifestMatches = when (modelId) {
            "whisper-base" ->
                target.name == "ggml-base.bin" &&
                    expectedBytes == 147951465L &&
                    expectedSha256 == "60ed5bc3dd14eea856493d334349b405782ddcaf0028d4b5df4088345fba2efe"
            "qwen2.5-0.5b-instruct-q4_k_m" ->
                target.name == "qwen2.5-0.5b-instruct-q4_k_m.gguf" &&
                    expectedBytes == 491400032L &&
                    expectedSha256 == "74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db"
            else -> false
        }
        if (!pinnedManifestMatches) {
            return Result.failure(errorData("The requested model does not match the pinned model manifest."))
        }

        return try {
            if (target.isFile &&
                target.length() == expectedBytes &&
                sha256(target) == expectedSha256
            ) {
                publishProgress(100, expectedBytes, expectedBytes, displayName, modelId)
                return success(expectedBytes)
            }
            if (target.exists() && !target.delete()) {
                throw IOException("Could not replace an invalid installed model.")
            }

            var receivedBytes = if (partial.isFile) partial.length() else 0L
            if (receivedBytes > expectedBytes) {
                if (!partial.delete()) throw IOException("Could not reset an oversized partial model.")
                receivedBytes = 0L
            }
            if (receivedBytes == expectedBytes) {
                if (sha256(partial) == expectedSha256) {
                    moveIntoPlace(partial, target)
                    publishProgress(100, expectedBytes, expectedBytes, displayName, modelId)
                    return success(expectedBytes)
                }
                if (!partial.delete()) throw IOException("The incomplete model failed checksum verification.")
                receivedBytes = 0L
            }

            setForegroundAsync(
                foregroundInfo(
                    modelId = modelId,
                    displayName = displayName,
                    percent = percent(receivedBytes, expectedBytes),
                    receivedBytes = receivedBytes,
                    totalBytes = expectedBytes
                )
            ).get(30, TimeUnit.SECONDS)

            val connection = openDownloadConnection(initialUri, receivedBytes)
            try {
                val status = connection.responseCode
                if (status == 408 || status == 429 || status >= 500) {
                    throw RetryableDownloadException("The model host temporarily returned HTTP $status.")
                }
                if (status != HttpURLConnection.HTTP_OK &&
                    status != HttpURLConnection.HTTP_PARTIAL
                ) {
                    throw IOException("The model host returned HTTP $status.")
                }

                if (status == HttpURLConnection.HTTP_PARTIAL && receivedBytes == 0L) {
                    throw IOException("The model host returned a partial response without a resume request.")
                }
                val append = status == HttpURLConnection.HTTP_PARTIAL && receivedBytes > 0L
                if (append) {
                    val range = connection.getHeaderField("Content-Range").orEmpty()
                    if (!range.startsWith("bytes $receivedBytes-")) {
                        throw IOException("The model host returned an invalid resume range.")
                    }
                } else {
                    receivedBytes = 0L
                    if (partial.exists() && !partial.delete()) {
                        throw IOException("Could not restart the partial model download.")
                    }
                }

                val declaredLength = connection.contentLengthLong
                if (declaredLength > expectedBytes - receivedBytes) {
                    throw IOException("The model host declared more bytes than the pinned model size.")
                }

                var lastNotificationAt = 0L
                var lastPublishedPercent = -1
                connection.inputStream.use { input ->
                    FileOutputStream(partial, append).use { output ->
                        val buffer = ByteArray(BUFFER_SIZE)
                        while (true) {
                            if (isStopped || Thread.currentThread().isInterrupted) {
                                throw InterruptedException("The model download was cancelled.")
                            }
                            val count = input.read(buffer)
                            if (count < 0) break
                            if (count == 0) continue

                            receivedBytes += count
                            if (receivedBytes > expectedBytes) {
                                throw IOException("The downloaded model exceeds its pinned size.")
                            }
                            output.write(buffer, 0, count)

                            val now = System.currentTimeMillis()
                            val currentPercent = percent(receivedBytes, expectedBytes)
                            if (currentPercent != lastPublishedPercent ||
                                now - lastNotificationAt >= NOTIFICATION_UPDATE_INTERVAL_MS
                            ) {
                                output.flush()
                                publishProgress(
                                    currentPercent,
                                    receivedBytes,
                                    expectedBytes,
                                    displayName,
                                    modelId
                                )
                                lastPublishedPercent = currentPercent
                                lastNotificationAt = now
                            }
                        }
                        output.fd.sync()
                    }
                }

                if (receivedBytes != expectedBytes) {
                    throw RetryableDownloadException(
                        "The download ended early ($receivedBytes of $expectedBytes bytes)."
                    )
                }
            } finally {
                connection.disconnect()
            }

            val actualSha = sha256(partial)
            if (actualSha != expectedSha256) {
                partial.delete()
                throw IOException("The downloaded model failed SHA-256 verification.")
            }

            moveIntoPlace(partial, target)
            publishProgress(100, expectedBytes, expectedBytes, displayName, modelId)
            success(expectedBytes)
        } catch (error: InterruptedException) {
            Thread.currentThread().interrupt()
            Result.failure(errorData(error.message ?: "The model download was cancelled."))
        } catch (error: RetryableDownloadException) {
            if (runAttemptCount < MAX_RETRY_ATTEMPTS) Result.retry()
            else Result.failure(errorData(error.message ?: "The model download repeatedly failed."))
        } catch (error: IOException) {
            if (isStopped) {
                Result.failure(errorData("The model download was cancelled."))
            } else if (runAttemptCount < MAX_RETRY_ATTEMPTS &&
                (error is java.net.SocketTimeoutException ||
                    error is java.net.UnknownHostException ||
                    error is java.net.ConnectException ||
                    error.cause is java.net.SocketTimeoutException ||
                    error.cause is java.net.UnknownHostException ||
                    error.cause is java.net.ConnectException)
            ) {
                Result.retry()
            } else {
                Result.failure(errorData(error.message ?: "The model download failed."))
            }
        } catch (error: Exception) {
            Result.failure(errorData(error.message ?: "The model download failed."))
        }
    }

    private fun openDownloadConnection(
        startUrl: URL,
        resumeFrom: Long
    ): HttpURLConnection {
        var current = startUrl
        for (redirect in 0..MAX_REDIRECTS) {
            if (current.protocol != "https" || current.host.isBlank() || current.userInfo != null) {
                throw IOException("The model host attempted an insecure or invalid redirect.")
            }
            val connection = (current.openConnection() as HttpURLConnection).apply {
                connectTimeout = CONNECT_TIMEOUT_MS
                readTimeout = READ_TIMEOUT_MS
                instanceFollowRedirects = false
                requestMethod = "GET"
                setRequestProperty("Accept", "application/octet-stream")
                setRequestProperty("User-Agent", "CUTAWAN-Android-Model-Download")
                if (resumeFrom > 0L) {
                    setRequestProperty("Range", "bytes=$resumeFrom-")
                }
            }
            val status = try {
                connection.responseCode
            } catch (error: Exception) {
                connection.disconnect()
                throw error
            }
            if (status in 300..399) {
                val location = connection.getHeaderField("Location")
                connection.disconnect()
                if (location.isNullOrBlank() || redirect == MAX_REDIRECTS) {
                    throw IOException("The model host exceeded its redirect limit.")
                }
                current = URL(current, location)
                continue
            }
            return connection
        }
        throw IOException("The model host exceeded its redirect limit.")
    }

    private fun publishProgress(
        percent: Int,
        receivedBytes: Long,
        totalBytes: Long,
        displayName: String,
        modelId: String
    ) {
        val value = percent.coerceIn(0, 100)
        val data = Data.Builder()
            .putString(KEY_MODEL_ID, modelId)
            .putString(KEY_DISPLAY_NAME, displayName)
            .putInt(KEY_PROGRESS, value)
            .putLong(KEY_RECEIVED_BYTES, receivedBytes)
            .putLong(KEY_TOTAL_BYTES, totalBytes)
            .build()
        setProgressAsync(data)
        setForegroundAsync(
            foregroundInfo(
                modelId = modelId,
                displayName = displayName,
                percent = value,
                receivedBytes = receivedBytes,
                totalBytes = totalBytes
            )
        )
    }

    private fun foregroundInfo(
        modelId: String,
        displayName: String,
        percent: Int,
        receivedBytes: Long,
        totalBytes: Long
    ): ForegroundInfo {
        ensureNotificationChannel()
        val cancelIntent = WorkManager.getInstance(applicationContext)
            .createCancelPendingIntent(id)
        val openAppIntent = Intent(applicationContext, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_IMMUTABLE
            } else {
                0
            }
        val openApp = PendingIntent.getActivity(
            applicationContext,
            4200 + (modelId.hashCode() and 0x7fffffff) % 900,
            openAppIntent,
            pendingFlags
        )
        val message = if (percent <= 0) {
            notificationText("جارٍ تنزيل $displayName", "Downloading $displayName")
        } else {
            notificationText(
                "تنزيل $displayName · $percent%",
                "Downloading $displayName · $percent%"
            )
        }
        val notification = NotificationCompat.Builder(applicationContext, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.stat_sys_download)
            .setContentTitle(notificationText("CUTAWAN — تنزيل نموذج", "CUTAWAN — Model download"))
            .setContentText(message)
            .setSubText(formatBytes(receivedBytes) + " / " + formatBytes(totalBytes))
            .setProgress(100, percent.coerceIn(0, 100), false)
            .setOngoing(true)
            .setAutoCancel(false)
            .setOnlyAlertOnce(true)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .setContentIntent(openApp)
            .addAction(
                android.R.drawable.ic_menu_close_clear_cancel,
                notificationText("إلغاء التنزيل", "Cancel download"),
                cancelIntent
            )
            .build()
        val serviceType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
        } else {
            0
        }
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ForegroundInfo(notificationId(modelId), notification, serviceType)
        } else {
            ForegroundInfo(notificationId(modelId), notification)
        }
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = applicationContext.getSystemService(
            Context.NOTIFICATION_SERVICE
        ) as NotificationManager
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                notificationText("تنزيل النماذج المحلية", "Local model downloads"),
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = notificationText(
                    "تنزيل نماذج Whisper وQwen والتحقق من سلامتها",
                    "Downloading and verifying Whisper and Qwen models"
                )
                setShowBadge(false)
            }
        )
    }

    private fun notificationText(arabic: String, english: String): String {
        val language = applicationContext.getSharedPreferences(
            "cutawan_notification_preferences",
            Context.MODE_PRIVATE
        ).getString("language", Locale.getDefault().language)
        return if (language == "ar") arabic else english
    }

    private fun success(bytes: Long): Result = Result.success(
        Data.Builder()
            .putString(KEY_MODEL_ID, inputData.getString(KEY_MODEL_ID))
            .putInt(KEY_PROGRESS, 100)
            .putLong(KEY_RECEIVED_BYTES, bytes)
            .putLong(KEY_TOTAL_BYTES, bytes)
            .build()
    )

    private fun errorData(message: String): Data =
        Data.Builder().putString(KEY_ERROR, message.take(1000)).build()

    private fun notificationId(modelId: String): Int =
        NOTIFICATION_ID_BASE + (modelId.hashCode() and 0x7fffffff) % 900

    private fun percent(received: Long, total: Long): Int =
        if (total <= 0L) 0 else ((received * 100L) / total).toInt().coerceIn(0, 99)

    private fun sha256(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().buffered().use { input ->
            val buffer = ByteArray(BUFFER_SIZE)
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                if (count > 0) digest.update(buffer, 0, count)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }

    private fun moveIntoPlace(partial: File, target: File) {
        if (target.exists() && !target.delete()) {
            throw IOException("Could not replace the old model file.")
        }
        if (!partial.renameTo(target)) {
            throw IOException("Could not commit the verified model file.")
        }
    }

    private fun formatBytes(bytes: Long): String {
        val megabytes = bytes / (1024.0 * 1024.0)
        return if (megabytes >= 1024.0) {
            String.format(Locale.ROOT, "%.2f GB", megabytes / 1024.0)
        } else {
            String.format(Locale.ROOT, "%.0f MB", megabytes)
        }
    }

    private class RetryableDownloadException(message: String) : IOException(message)

    companion object {
        const val KEY_MODEL_ID = "modelId"
        const val KEY_DISPLAY_NAME = "displayName"
        const val KEY_URL = "modelUrl"
        const val KEY_TARGET_PATH = "targetPath"
        const val KEY_EXPECTED_BYTES = "expectedBytes"
        const val KEY_EXPECTED_SHA256 = "expectedSha256"
        const val KEY_PROGRESS = "progressPercent"
        const val KEY_RECEIVED_BYTES = "receivedBytes"
        const val KEY_TOTAL_BYTES = "totalBytes"
        const val KEY_ERROR = "error"

        const val STATUS_UNKNOWN = "not_found"

        private const val CHANNEL_ID = "cutawan_model_downloads"
        private const val NOTIFICATION_ID_BASE = 4200
        private const val BUFFER_SIZE = 64 * 1024
        private const val CONNECT_TIMEOUT_MS = 20_000
        private const val READ_TIMEOUT_MS = 60_000
        private const val MAX_REDIRECTS = 8
        private const val MAX_RETRY_ATTEMPTS = 5
        private const val NOTIFICATION_UPDATE_INTERVAL_MS = 800L
        private const val MIN_MODEL_BYTES = 1_000_000L
        private const val MAX_MODEL_BYTES = 2_000_000_000L
        private val SUPPORTED_MODEL_IDS = setOf(
            "whisper-base",
            "qwen2.5-0.5b-instruct-q4_k_m"
        )
    }
}

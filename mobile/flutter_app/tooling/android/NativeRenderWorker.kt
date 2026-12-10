package com.m5ham3ds.cutawan_mobile

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.app.PendingIntent
import android.content.pm.ApplicationInfo
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.SystemClock
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.work.Data
import androidx.work.ForegroundInfo
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.Locale
import java.util.concurrent.TimeUnit

@androidx.annotation.Keep
class NativeRenderWorker(
    context: Context,
    parameters: WorkerParameters
) : Worker(context, parameters) {

    override fun doWork(): Result {
        val renderId = inputData.getString(KEY_RENDER_ID)
            ?: return Result.failure(errorData("Render identity is missing."))
        val renderKey = inputData.getString(KEY_RENDER_KEY)
            ?: return Result.failure(errorData("Render fingerprint is missing."))
        val projectId = inputData.getString(KEY_PROJECT_ID)
            ?: return Result.failure(errorData("Project identity is missing."))
        if (!projectId.matches(Regex("^[A-Za-z0-9_-]{1,160}$"))) {
            return Result.failure(errorData("Project identity is invalid."))
        }

        return try {
            setForegroundAsync(foregroundInfo(0, projectId)).get(30, TimeUnit.SECONDS)
            val previous = NativeRenderStore.readCompletion(applicationContext, renderKey)
            if (previous != null) {
                return Result.success(
                    Data.Builder()
                        .putString(KEY_RESULT_JSON, JSONObject(previous).toString())
                        .putInt(KEY_PROGRESS, 100)
                        .build()
                )
            }
            val request = NativeRenderStore.readRequest(applicationContext, renderId)
            val engine = NativeRenderEngine(applicationContext)
            val result = engine.render(
                request = request,
                onProgress = { progress ->
                    val value = progress.coerceIn(0, 100)
                    pauseAtNativeRenderForLifecycleTest(request, projectId, value)
                    setProgressAsync(Data.Builder().putInt(KEY_PROGRESS, value).build())
                    setForegroundAsync(foregroundInfo(value, projectId))
                },
                shouldStop = { isStopped || Thread.currentThread().isInterrupted }
            )
            if (isStopped) {
                throw InterruptedException("Render was cancelled.")
            }
            NativeRenderStore.writeCompletion(
                applicationContext,
                renderKey,
                renderId,
                projectId,
                result
            )
            Result.success(
                Data.Builder()
                    .putString(KEY_RESULT_JSON, JSONObject(result).toString())
                    .putInt(KEY_PROGRESS, 100)
                    .build()
            )
        } catch (error: InterruptedException) {
            Thread.currentThread().interrupt()
            Result.failure(errorData(error.message ?: "Render was cancelled."))
        } catch (error: Throwable) {
            Result.failure(errorData(error.message ?: "Background video export failed."))
        }
    }


    /**
     * Debug-only native-render lifecycle gate for two distinct emulator cases:
     * ordinary process death (adb "am crash") and explicit Android Force Stop.
     * Neither mode is compiled into a production export request.
     */
    private fun pauseAtNativeRenderForLifecycleTest(
        request: Map<String, Any?>,
        projectId: String,
        progress: Int,
    ) {
        val isDebuggable =
            applicationContext.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0
        val lifecycleMode = when {
            request["processDeathTest"] == true -> "process_death"
            request["forceStopTest"] == true -> "force_stop"
            else -> return
        }
        if (!isDebuggable || progress < 5) return

        val marker = File(applicationContext.filesDir, LIFECYCLE_TEST_MARKER)
        if (!marker.isFile) return
        val state = JSONObject(marker.readText())
        if (state.optString("projectId") != projectId ||
            state.optString("lifecycleMode") != lifecycleMode) {
            return
        }
        val expiresAt = state.optLong("expiresAtEpochMs", 0L)
        if (expiresAt <= System.currentTimeMillis()) {
            throw IllegalStateException("The native-render $lifecycleMode marker expired.")
        }

        val modeToken = lifecycleMode.uppercase(Locale.ROOT)
        when (state.optString("nativeRenderState")) {
            "armed" -> {
                state.put("nativeRenderState", "paused")
                marker.writeText(state.toString())
                Log.i(
                    LIFECYCLE_TEST_TAG,
                    "CUTAWAN_${modeToken}_NATIVE_READY:$projectId:$progress",
                )
                val deadline = SystemClock.elapsedRealtime() + LIFECYCLE_TEST_TIMEOUT_MS
                while (SystemClock.elapsedRealtime() < deadline) {
                    if (isStopped || Thread.currentThread().isInterrupted) {
                        throw InterruptedException(
                            "Native render $lifecycleMode gate was stopped.",
                        )
                    }
                    Thread.sleep(200L)
                }
                throw IllegalStateException(
                    "The emulator did not complete the $lifecycleMode termination action.",
                )
            }
            "paused" -> {
                state.put("nativeRenderState", "resumed")
                marker.writeText(state.toString())
                Log.i(
                    LIFECYCLE_TEST_TAG,
                    "CUTAWAN_${modeToken}_NATIVE_RESUMED:$projectId:$progress",
                )
            }
        }
    }

    private fun errorData(message: String): Data =
        Data.Builder().putString(KEY_ERROR, message.take(1500)).build()

    private fun notificationText(arabic: String, english: String): String {
        val language = applicationContext.getSharedPreferences(
            "cutawan_notification_preferences",
            Context.MODE_PRIVATE
        ).getString("language", Locale.getDefault().language)
        return if (language == "ar") arabic else english
    }

    private fun foregroundInfo(progress: Int, projectId: String): ForegroundInfo {
        ensureNotificationChannel()
        val cancelIntent = WorkManager.getInstance(applicationContext).createCancelPendingIntent(id)
        val openIntent = Intent(applicationContext, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(MainActivity.EXTRA_NOTIFICATION_PROJECT_ID, projectId)
        }
        val pendingFlags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_IMMUTABLE
            } else {
                0
            }
        val openProjectIntent = PendingIntent.getActivity(
            applicationContext,
            4109 + (projectId.hashCode() and 0x7fffffff) % 100000,
            openIntent,
            pendingFlags
        )
        val notification = NotificationCompat.Builder(applicationContext, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.stat_sys_upload)
            .setContentTitle(notificationText("CUTAWAN — تصدير الفيديو", "CUTAWAN — Video export"))
            .setContentText(
                if (progress <= 0) notificationText("جارٍ تجهيز التصدير", "Preparing export")
                else notificationText("جارٍ إخراج المقطع · $progress%", "Rendering clip · $progress%")
            )
            .setProgress(100, progress.coerceIn(0, 100), false)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(openProjectIntent)
            .setOnlyAlertOnce(true)
            .setCategory(NotificationCompat.CATEGORY_PROGRESS)
            .addAction(
                android.R.drawable.ic_menu_close_clear_cancel,
                notificationText("إلغاء التصدير", "Cancel export"),
                cancelIntent
            )
            .build()
        val type = if (Build.VERSION.SDK_INT >= 35) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROCESSING
        } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
        } else {
            0
        }
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ForegroundInfo(NOTIFICATION_ID, notification, type)
        } else {
            ForegroundInfo(NOTIFICATION_ID, notification)
        }
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = applicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                notificationText("تصدير الفيديو", "Video export"),
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = notificationText(
                    "حالة تصدير المقاطع في CUTAWAN",
                    "CUTAWAN video export progress"
                )
                setShowBadge(false)
            }
        )
    }

    companion object {
        const val KEY_RENDER_ID = "renderId"
        const val KEY_RENDER_KEY = "renderKey"
        const val KEY_PROJECT_ID = "projectId"
        const val KEY_RESULT_JSON = "resultJson"
        const val KEY_ERROR = "error"
        const val KEY_PROGRESS = "progress"
        private const val LIFECYCLE_TEST_MARKER = "cutawan-native-lifecycle-test.json"
        private const val LIFECYCLE_TEST_TAG = "CutawanNativeLifecycle"
        private const val LIFECYCLE_TEST_TIMEOUT_MS = 180_000L
        private const val CHANNEL_ID = "cutawan_video_exports"
        private const val NOTIFICATION_ID = 4109
    }
}

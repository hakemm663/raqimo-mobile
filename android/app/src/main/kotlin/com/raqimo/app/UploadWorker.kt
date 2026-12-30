package com.raqimo.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.ServiceInfo
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.work.CoroutineWorker
import androidx.work.ForegroundInfo
import androidx.work.WorkManager
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import java.io.File
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.withContext

/** Puts the video of a post in its place, with a notification that shows how far it is and can stop it. */
class UploadWorker(context: Context, params: WorkerParameters) : CoroutineWorker(context, params) {
    override suspend fun getForegroundInfo(): ForegroundInfo = info(0)

    override suspend fun doWork(): Result = withContext(Dispatchers.IO) {
        // Android may refuse a foreground start; the upload then runs as ordinary work.
        runCatching { setForeground(info(0)) }
        val file = File(inputData.getString("path").orEmpty())
        val total = file.length()
        try {
            val c = URL(inputData.getString("url")).openConnection() as HttpURLConnection
            try {
                c.requestMethod = "PUT"
                c.doOutput = true
                c.connectTimeout = 30_000
                c.readTimeout = 60_000
                c.setFixedLengthStreamingMode(total)
                c.setRequestProperty("Content-Type", inputData.getString("type"))
                var sent = 0L
                var shown = 0
                c.outputStream.use { to ->
                    file.inputStream().use { from ->
                        val buffer = ByteArray(64 * 1024)
                        while (true) {
                            ensureActive()
                            val n = from.read(buffer)
                            if (n < 0) break
                            to.write(buffer, 0, n)
                            sent += n
                            val percent = (sent * 100 / total).toInt()
                            if (percent > shown) {
                                shown = percent
                                setProgress(workDataOf("part" to percent / 100.0))
                                if (percent % 5 == 0) notify(percent)
                            }
                        }
                    }
                }
                if (c.responseCode in 200..299) Result.success() else Result.failure(workDataOf("why" to "failed"))
            } finally {
                c.disconnect()
            }
        } catch (_: IOException) {
            // Waits for the connection to come back and starts again.
            if (runAttemptCount < 5) Result.retry() else Result.failure(workDataOf("why" to "offline"))
        }
    }

    private fun notify(percent: Int) =
        applicationContext.getSystemService(NotificationManager::class.java).notify(ID, build(percent))

    private fun build(percent: Int): Notification {
        val title = inputData.getString("title").orEmpty()
        val manager = applicationContext.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(NotificationChannel(CHANNEL, title, NotificationManager.IMPORTANCE_LOW))
        }
        return NotificationCompat.Builder(applicationContext, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat_raqimo)
            .setContentTitle(title)
            .setProgress(100, percent, percent == 0)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .addAction(
                0, applicationContext.getString(android.R.string.cancel),
                WorkManager.getInstance(applicationContext).createCancelPendingIntent(id),
            )
            .build()
    }

    private fun info(percent: Int) = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        ForegroundInfo(ID, build(percent), ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC)
    } else {
        ForegroundInfo(ID, build(percent))
    }

    private companion object {
        const val CHANNEL = "raqimo_uploads"
        const val ID = 4711
    }
}

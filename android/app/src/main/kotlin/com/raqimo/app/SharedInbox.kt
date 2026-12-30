package com.raqimo.app

import android.app.Activity
import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.webkit.MimeTypeMap
import androidx.core.content.IntentCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.UUID
import java.util.concurrent.Executors

/** A photo or video another app shares into Raqimo (see lib/core/share/shared_inbox.dart). */
class SharedInbox(private val activity: Activity) {
    private val main = Handler(Looper.getMainLooper())
    private val background = Executors.newSingleThreadExecutor()
    private var waiting: Uri? = null

    fun receive(intent: Intent?) {
        if (intent?.action != Intent.ACTION_SEND) return
        // From the list of recent apps Android gives the old one again.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val uri = IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java) ?: return
        // Never a path, nor a file of our own: another app could ask us to post what only we can read.
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) return
        if (uri.authority.orEmpty().startsWith(activity.packageName)) return
        waiting = uri
    }

    fun listen(messenger: BinaryMessenger) = MethodChannel(messenger, "raqimo/shared").setMethodCallHandler { call, result ->
        if (call.method != "take") return@setMethodCallHandler result.notImplemented()
        val uri = waiting ?: return@setMethodCallHandler result.success(null)
        waiting = null
        background.execute {
            val out = runCatching { copy(uri) }
            main.post { out.fold({ result.success(it) }, { result.error("unreadable", null, null) }) }
        }
    }

    /** The other app lets us read only for a short time. */
    private fun copy(uri: Uri): Map<String, Any>? {
        val type = activity.contentResolver.getType(uri).orEmpty()
        val video = type.startsWith("video/")
        if (!video && !type.startsWith("image/")) return null
        val folder = File(activity.cacheDir, "shared").apply { deleteRecursively(); mkdirs() }
        val ending = MimeTypeMap.getSingleton().getExtensionFromMimeType(type) ?: if (video) "mp4" else "jpg"
        val file = File(folder, "${UUID.randomUUID()}.$ending")
        val limit = if (video) MAX_VIDEO else MAX_PICTURE
        activity.contentResolver.openInputStream(uri)!!.use { from ->
            file.outputStream().use { to ->
                val part = ByteArray(1 shl 16)
                var all = 0L
                while (true) {
                    val n = from.read(part)
                    if (n < 0) break
                    all += n
                    if (all > limit) throw IOException("too big")
                    to.write(part, 0, n)
                }
            }
        }
        return mapOf("path" to file.path, "video" to video)
    }

    private companion object {
        const val MAX_VIDEO = 2L * 1024 * 1024 * 1024
        const val MAX_PICTURE = 60L * 1024 * 1024
    }
}

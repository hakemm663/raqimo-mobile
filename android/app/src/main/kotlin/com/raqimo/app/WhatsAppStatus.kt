package com.raqimo.app

import android.app.Activity
import android.content.ClipData
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Hands a picture, video or text to WhatsApp or WhatsApp Business. The person
 * chooses "My status" there: no app can publish a Status by itself.
 */
class WhatsAppStatus(private val activity: Activity) {
    fun listen(messenger: BinaryMessenger) = MethodChannel(messenger, "raqimo/status").setMethodCallHandler { call, result ->
        if (call.method != "open") return@setMethodCallHandler result.notImplemented()
        result.success(runCatching { open(call.argument("path"), call.argument("type"), call.argument("text")) }.getOrDefault(false))
    }

    /** False when neither is installed. */
    private fun open(path: String?, type: String?, text: String?): Boolean {
        val send = Intent(Intent.ACTION_SEND).setType(type ?: "text/plain")
        if (text != null) send.putExtra(Intent.EXTRA_TEXT, text)
        if (path != null) {
            val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.status", File(path))
            send.putExtra(Intent.EXTRA_STREAM, uri).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            send.clipData = ClipData.newRawUri(null, uri)
        }
        val installed = listOf("com.whatsapp", "com.whatsapp.w4b").map { Intent(send).setPackage(it) }
            .filter { it.resolveActivity(activity.packageManager) != null }
        when (installed.size) {
            0 -> return false
            1 -> activity.startActivity(installed[0])
            // Both: the person chooses between the two.
            else -> activity.startActivity(
                Intent.createChooser(installed[0], null).putExtra(Intent.EXTRA_INITIAL_INTENTS, arrayOf(installed[1])),
            )
        }
        return true
    }
}

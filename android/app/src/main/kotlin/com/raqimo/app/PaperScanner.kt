package com.raqimo.app

import android.app.Activity
import android.content.Intent
import com.google.mlkit.vision.documentscanner.GmsDocumentScannerOptions
import com.google.mlkit.vision.documentscanner.GmsDocumentScanning
import com.google.mlkit.vision.documentscanner.GmsDocumentScanningResult
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/**
 * Google's paper scanner (it runs in Play services, so the app needs no camera
 * permission for it). The pages come back as one PDF; the scanner's own copy is
 * removed once it is read (see lib/features/hr/presentation/document_source.dart).
 */
class PaperScanner(private val activity: Activity) {
    private var result: MethodChannel.Result? = null

    fun scan(answer: MethodChannel.Result) {
        if (result != null) return answer.success(null)
        result = answer
        val options = GmsDocumentScannerOptions.Builder()
            .setGalleryImportAllowed(false)
            .setResultFormats(GmsDocumentScannerOptions.RESULT_FORMAT_PDF)
            .setScannerMode(GmsDocumentScannerOptions.SCANNER_MODE_FULL)
            .build()
        GmsDocumentScanning.getClient(options).getStartScanIntent(activity)
            .addOnSuccessListener { sender ->
                try {
                    activity.startIntentSenderForResult(sender, REQUEST, null, 0, 0, 0)
                } catch (_: Exception) {
                    fail("unavailable")
                }
            }
            .addOnFailureListener { fail("unavailable") }
    }

    /** True when the answer was for the scanner. */
    fun onResult(request: Int, code: Int, data: Intent?): Boolean {
        if (request != REQUEST) return false
        val uri = GmsDocumentScanningResult.fromActivityResultIntent(data)?.pdf?.uri
        if (code != Activity.RESULT_OK || uri == null) {
            finish { it.success(null) }
            return true
        }
        thread {
            val bytes = try {
                activity.contentResolver.openInputStream(uri)?.use { it.readBytes() }
            } catch (_: Exception) {
                null
            }
            if (uri.scheme == "file") uri.path?.let { File(it).delete() }
            activity.runOnUiThread { if (bytes == null) fail("failed") else finish { it.success(bytes) } }
        }
        return true
    }

    private fun fail(code: String) = finish { it.error(code, null, null) }

    private fun finish(answer: (MethodChannel.Result) -> Unit) {
        val waiting = result ?: return
        result = null
        answer(waiting)
    }

    private companion object {
        const val REQUEST = 5012
    }
}

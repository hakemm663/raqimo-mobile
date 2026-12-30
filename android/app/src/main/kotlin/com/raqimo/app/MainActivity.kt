package com.raqimo.app

import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val scanner = PaperScanner(this)
    private val postMedia = PostMedia(this)
    private val shared = SharedInbox(this)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "raqimo/scanner").setMethodCallHandler { call, result ->
            if (call.method == "scan") scanner.scan(result) else result.notImplemented()
        }
        postMedia.listen(flutterEngine.dartExecutor.binaryMessenger)
        WhatsAppStatus(this).listen(flutterEngine.dartExecutor.binaryMessenger)
        // The kitchen stays readable all day.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "raqimo/screen").setMethodCallHandler { call, result ->
            if (call.method != "awake") return@setMethodCallHandler result.notImplemented()
            if (call.arguments == true) window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            else window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            result.success(null)
        }
        shared.listen(flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        shared.receive(intent)
    }

    @Deprecated("The base class still answers this way")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (!scanner.onResult(requestCode, resultCode, data)) super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (savedInstanceState == null) shared.receive(intent)
        // Money and customers do not show in the list of recent apps. Screenshots the
        // person takes still work. Android 13 and newer have this switch.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) setRecentsScreenshotEnabled(false)
    }
}

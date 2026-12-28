package com.ratpdf.ratpdf

import android.media.MediaScannerConnection
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MEDIA_SCANNER_CHANNEL)
            .setMethodCallHandler { call, result ->
                val path = call.argument<String>("path")
                when {
                    call.method != "scanFile" -> result.notImplemented()
                    path == null -> result.error("INVALID_PATH", "Path is null", null)
                    else -> {
                        MediaScannerConnection.scanFile(this, arrayOf(path), null, null)
                        result.success(null)
                    }
                }
            }
    }

    private companion object {
        const val MEDIA_SCANNER_CHANNEL = "com.ratpdf/media_scanner"
    }
}

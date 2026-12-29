package com.example.tripquickly_apk

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingPhoto: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Opens phone, WhatsApp and email links. See contact_launcher.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tripquickly/links")
            .setMethodCallHandler { call, result ->
                if (call.method == "open") {
                    result.success(open(call.arguments as String))
                } else {
                    result.notImplemented()
                }
            }
        // Chooses a profile photo. See photo_picker.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tripquickly/photos")
            .setMethodCallHandler { call, result ->
                if (call.method == "pick") pickPhoto(result) else result.notImplemented()
            }
    }

    private fun pickPhoto(result: MethodChannel.Result) {
        pendingPhoto?.success(null)
        pendingPhoto = result
        val intent = Intent(Intent.ACTION_GET_CONTENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("image/*")
        try {
            startActivityForResult(intent, PICK_PHOTO)
        } catch (e: ActivityNotFoundException) {
            pendingPhoto = null
            result.error("no_app", e.message, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PICK_PHOTO) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingPhoto ?: return
        pendingPhoto = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        // Photos in the cloud can take a while to arrive.
        Thread {
            val photo = runCatching {
                contentResolver.openInputStream(uri)!!.use { it.readBytes() }
            }
            runOnUiThread {
                photo.fold(
                    { result.success(it) },
                    { result.error("unreadable", it.message, null) },
                )
            }
        }.start()
    }

    private fun open(link: String): Boolean {
        val uri = Uri.parse(link)
        val action = when (uri.scheme) {
            "tel" -> Intent.ACTION_DIAL
            "mailto" -> Intent.ACTION_SENDTO
            else -> Intent.ACTION_VIEW
        }
        return try {
            startActivity(Intent(action, uri))
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    private companion object {
        const val PICK_PHOTO = 71
    }
}

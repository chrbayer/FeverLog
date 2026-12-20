package com.chrbayer.feverlog

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.TimeZone

/** What Dart cannot find out or open by itself. */
class MainActivity : FlutterActivity() {
    private var pendingOpen: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.chrbayer.feverlog/system")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // A daily reminder needs the zone to stay right when the
                    // clocks change.
                    "timeZone" -> result.success(TimeZone.getDefault().id)
                    "isXiaomi" -> result.success(isXiaomi())
                    "openAutostart" -> {
                        openAutostart()
                        result.success(null)
                    }
                    "openAppSettings" -> {
                        openAppSettings()
                        result.success(null)
                    }
                    "openDocument" -> openDocument(result)
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Lets the user pick any file and hands back its bytes, or null when
     * nothing was picked. Cloud apps such as Nextcloud fetch the file only
     * now, so it is read off the main thread, where a slow download would
     * make Android close the app.
     */
    private fun openDocument(result: MethodChannel.Result) {
        if (pendingOpen != null) {
            result.error("busy", "A file is already being picked", null)
            return
        }
        pendingOpen = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            // No type filter: providers label JSON too differently.
            .setType("*/*")
        try {
            startActivityForResult(intent, OPEN_DOCUMENT)
        } catch (e: RuntimeException) {
            pendingOpen = null
            result.error("unavailable", e.toString(), null)
        }
    }

    @Deprecated("Still the way to get a result in a FlutterActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != OPEN_DOCUMENT) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingOpen ?: return
        pendingOpen = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        Thread {
            val outcome = try {
                Result.success(read(uri))
            } catch (e: Throwable) {
                // Anything from a provider, a lost connection or too much
                // data: a message in the app, never a crash.
                Result.failure(e)
            }
            runOnUiThread {
                outcome.fold(
                    { result.success(it) },
                    { result.error("read", it.toString(), null) },
                )
            }
        }.start()
    }

    private fun read(uri: Uri): ByteArray {
        val input = contentResolver.openInputStream(uri)
            ?: throw java.io.IOException("No stream for $uri")
        input.use {
            val out = ByteArrayOutputStream()
            val buffer = ByteArray(64 * 1024)
            while (true) {
                val count = it.read(buffer)
                if (count < 0) break
                out.write(buffer, 0, count)
                if (out.size() > MAX_DOCUMENT_BYTES) {
                    throw java.io.IOException("More than $MAX_DOCUMENT_BYTES bytes")
                }
            }
            return out.toByteArray()
        }
    }

    private fun isXiaomi() = Build.MANUFACTURER.lowercase() in setOf("xiaomi", "redmi", "poco")

    /** Not a public screen, so it may be missing or closed to other apps. */
    private fun openAutostart() {
        val autostart = Intent().setComponent(
            ComponentName(
                "com.miui.securitycenter",
                "com.miui.permcenter.autostart.AutoStartManagementActivity",
            ),
        )
        try {
            startActivity(autostart)
        } catch (_: RuntimeException) {
            // Xiaomi repeats the switch on the app's own page.
            openAppSettings()
        }
    }

    private fun openAppSettings() = startActivity(
        Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", packageName, null),
        ),
    )

    private companion object {
        const val OPEN_DOCUMENT = 4711

        /** Years of readings are a few megabytes; more is no backup. */
        const val MAX_DOCUMENT_BYTES = 64 * 1024 * 1024
    }
}

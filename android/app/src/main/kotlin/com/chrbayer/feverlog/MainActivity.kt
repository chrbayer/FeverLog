package com.chrbayer.feverlog

import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

/** What Dart cannot find out or open by itself. */
class MainActivity : FlutterActivity() {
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
                    else -> result.notImplemented()
                }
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
}

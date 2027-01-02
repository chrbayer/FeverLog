package com.chrbayer.feverlog

import android.app.Activity
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.DocumentsContract
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileInputStream
import java.util.TimeZone

/** What Dart cannot find out or open by itself. */
class MainActivity : FlutterActivity() {
    private var pendingOpen: MethodChannel.Result? = null
    private var pickedWhileClosed: Uri? = null
    private var pendingSave: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Brought back after Android had closed the app, it still carries the
        // intent it was first started with. A reminder tapped back then must
        // not open a new reading again; a new tap comes as a new intent.
        if (savedInstanceState != null) intent = Intent(Intent.ACTION_MAIN)
        super.onCreate(savedInstanceState)
    }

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
                    "pickedDocument" -> pickedDocument(result)
                    "saveDocument" -> saveDocument(
                        call.argument<String>("name")!!,
                        call.argument<String>("mimeType")!!,
                        call.argument<ByteArray>("bytes")!!,
                        result,
                    )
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
    /** The file picked while Android had closed the app, or null. */
    private fun pickedDocument(result: MethodChannel.Result) {
        val uri = pickedWhileClosed
        pickedWhileClosed = null
        if (uri == null) result.success(null) else answer(result, uri)
    }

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

    /**
     * Lets the user choose where to keep a file. The contents wait in the
     * cache rather than in memory: Android may close the app behind the file
     * picker, and an empty file must not pass for a backup.
     *
     * Answers with an empty text if the file read back is the same, with what
     * is wrong if not, and with null if no place was chosen.
     */
    private fun saveDocument(
        name: String,
        mimeType: String,
        bytes: ByteArray,
        result: MethodChannel.Result,
    ) {
        if (pendingSave != null) {
            result.error("busy", "A file is already being saved", null)
            return
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType(mimeType)
            .putExtra(Intent.EXTRA_TITLE, name)
            // Otherwise the picker opens where it was last, perhaps in a cloud.
            .putExtra(
                DocumentsContract.EXTRA_INITIAL_URI,
                DocumentsContract.buildDocumentUri(
                    "com.android.externalstorage.documents",
                    "primary:Download",
                ),
            )
            .addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION,
            )
        try {
            waitingFile().writeBytes(bytes)
            pendingSave = result
            startActivityForResult(intent, SAVE_DOCUMENT)
        } catch (e: Exception) {
            pendingSave = null
            waitingFile().delete()
            result.error("unavailable", e.toString(), null)
        }
    }

    private fun waitingFile() = File(cacheDir, "waiting-to-be-saved")

    /** [pendingSave] is missing if the app was closed in the meantime. */
    private fun onSaveResult(uri: Uri?) {
        val result = pendingSave
        val file = waitingFile()
        if (uri == null) {
            pendingSave = null
            file.delete()
            result?.success(null)
            return
        }
        Thread {
            val outcome = try {
                val output = contentResolver.openOutputStream(uri, "wt")
                    ?: throw java.io.IOException("No stream for $uri")
                output.use { out -> file.inputStream().use { it.copyTo(out) } }
                Result.success(problemWith(uri, file.readBytes()) ?: "")
            } catch (e: Throwable) {
                Result.failure(e)
            }
            file.delete()
            runOnUiThread {
                pendingSave = null
                outcome.fold(
                    { result?.success(it) },
                    { result?.error("write", it.toString(), null) },
                )
            }
        }.start()
    }

    /**
     * Null if the file holds just [expected], otherwise what is wrong. Cloud
     * apps may need a moment before they hand the file out again.
     */
    private fun problemWith(uri: Uri, expected: ByteArray): String? {
        var problem = ""
        repeat(READ_BACK_TRIES) { attempt ->
            if (attempt > 0) Thread.sleep(READ_BACK_PAUSE_MS)
            problem = try {
                val found = readBack(uri)
                if (found.contentEquals(expected)) return null
                "${found.size} / ${expected.size} B"
            } catch (e: Exception) {
                e.toString()
            }
        }
        return problem
    }

    /**
     * Some file pickers allow only writing to the new file. Opened for both,
     * Android asks for no more than that.
     */
    private fun readBack(uri: Uri): ByteArray = try {
        read(uri)
    } catch (_: SecurityException) {
        val file = contentResolver.openFileDescriptor(uri, "rw")
            ?: throw java.io.IOException("No file for $uri")
        file.use { FileInputStream(it.fileDescriptor).readBytes() }
    }

    @Deprecated("Still the way to get a result in a FlutterActivity")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == SAVE_DOCUMENT) {
            onSaveResult(data?.data.takeIf { resultCode == Activity.RESULT_OK })
            return
        }
        if (requestCode != OPEN_DOCUMENT) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pendingOpen
        pendingOpen = null
        val uri = data?.data.takeIf { resultCode == Activity.RESULT_OK }
        when {
            // Whoever asked is gone; the app asks again once it has started.
            result == null -> pickedWhileClosed = uri
            uri == null -> result.success(null)
            else -> answer(result, uri)
        }
    }

    /** Reads in the background: a cloud app may have to fetch the file. */
    private fun answer(result: MethodChannel.Result, uri: Uri) {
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
        const val SAVE_DOCUMENT = 4712
        const val READ_BACK_TRIES = 6
        const val READ_BACK_PAUSE_MS = 500L

        /** Years of readings are a few megabytes; more is no backup. */
        const val MAX_DOCUMENT_BYTES = 64 * 1024 * 1024
    }
}

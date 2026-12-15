package io.github.chatgptopenaiagi.lo_shu_calculator

import android.app.Activity
import android.content.ClipData
import android.content.ContentProvider
import android.content.ContentValues
import android.content.Intent
import android.database.Cursor
import android.database.MatrixCursor
import android.net.Uri
import android.os.ParcelFileDescriptor
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.FileNotFoundException
import java.io.IOException
import java.util.UUID

private const val CREATE_REPORT = 510

class MainActivity : FlutterActivity() {
    private var pending: Pair<ByteArray, MethodChannel.Result>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "lo_shu/files")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "save" -> {
                            if (pending != null) {
                                result.error("busy", null, null)
                                return@setMethodCallHandler
                            }
                            val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = call.argument<String>("mime")!!
                                putExtra(Intent.EXTRA_TITLE, call.argument<String>("name")!!)
                            }
                            pending = Pair(call.argument<ByteArray>("bytes")!!, result)
                            startActivityForResult(intent, CREATE_REPORT)
                        }
                        "share" -> {
                            val uri = Uri.Builder().scheme("content")
                                .authority("$packageName.reports")
                                .appendPath(UUID.randomUUID().toString())
                                .appendPath("Lo-Shu.pdf").build()
                            ReportProvider.report = Pair(uri, call.argument<ByteArray>("bytes")!!)
                            val share = Intent(Intent.ACTION_SEND).apply {
                                type = "application/pdf"
                                putExtra(Intent.EXTRA_STREAM, uri)
                                clipData = ClipData.newUri(contentResolver, "Lo Shu", uri)
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                            }
                            startActivity(Intent.createChooser(share, null))
                            result.success(null)
                        }
                        "clear" -> {
                            ReportProvider.report = null
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    if (call.method == "save") pending = null
                    if (call.method == "share") ReportProvider.report = null
                    result.error("unavailable", null, null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != CREATE_REPORT) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val (bytes, result) = pending ?: return
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(false)
            return
        }
        Thread {
            try {
                (contentResolver.openOutputStream(uri, "wt") ?: throw IOException()).use { it.write(bytes) }
                runOnUiThread { result.success(true) }
            } catch (_: Exception) {
                runOnUiThread { result.error("write", null, null) }
            }
        }.start()
    }

    override fun onDestroy() {
        pending = null
        if (isFinishing) ReportProvider.report = null
        super.onDestroy()
    }
}

/** At most one explicit PDF share. No cache file, path access or write endpoint. */
class ReportProvider : ContentProvider() {
    companion object {
        @Volatile var report: Pair<Uri, ByteArray>? = null
    }
    override fun onCreate() = true
    override fun getType(uri: Uri): String? =
        if (report?.first == uri) "application/pdf" else null
    override fun query(uri: Uri, projection: Array<out String>?, selection: String?,
                       selectionArgs: Array<out String>?, sortOrder: String?): Cursor? {
        val bytes = report?.takeIf { it.first == uri }?.second ?: return null
        val fields = projection ?: arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
        return MatrixCursor(fields).apply {
            addRow(fields.map {
                when (it) {
                    OpenableColumns.DISPLAY_NAME -> "Lo-Shu.pdf"
                    OpenableColumns.SIZE -> bytes.size
                    else -> null
                }
            })
        }
    }

    override fun openFile(uri: Uri, mode: String): ParcelFileDescriptor {
        val bytes = report?.takeIf { it.first == uri && mode == "r" }?.second
            ?: throw FileNotFoundException()
        return openPipeHelper(uri, "application/pdf", null, bytes) { fd, _, _, _, payload ->
            try {
                ParcelFileDescriptor.AutoCloseOutputStream(fd).use { it.write(payload) }
            } catch (_: IOException) {
                // A recipient can close the read end at any time.
            }
        }
    }
    override fun insert(uri: Uri, values: ContentValues?): Uri? = null
    override fun update(uri: Uri, values: ContentValues?, selection: String?,
                        selectionArgs: Array<out String>?) = 0
    override fun delete(uri: Uri, selection: String?, selectionArgs: Array<out String>?) = 0
}

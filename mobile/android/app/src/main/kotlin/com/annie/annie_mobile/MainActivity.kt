package com.annie.annie_mobile

import android.app.Activity
import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "annie/photo_capture"
    private val galleryRequestCode = 4101
    private val cameraRequestCode = 4102
    private var pendingResult: MethodChannel.Result? = null
    private var cameraFile: File? = null
    private val photoExecutor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickFromGallery" -> launchGallery(result)
                    "captureWithCamera" -> launchCamera(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun startRequest(result: MethodChannel.Result): Boolean {
        if (pendingResult != null) {
            result.error("request_in_progress", "Ya hay una selección de foto abierta.", null)
            return false
        }
        pendingResult = result
        return true
    }

    private fun launchGallery(result: MethodChannel.Result) {
        if (!startRequest(result)) return
        try {
            val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                addCategory(Intent.CATEGORY_OPENABLE)
                type = "image/*"
            }
            startActivityForResult(intent, galleryRequestCode)
        } catch (error: Exception) {
            pendingResult = null
            result.error("gallery_unavailable", "No se pudo abrir la galería.", error.message)
        }
    }

    private fun launchCamera(result: MethodChannel.Result) {
        if (!startRequest(result)) return
        try {
            val file = File(cacheDir, "annie-${UUID.randomUUID()}.jpg")
            cameraFile = file
            val uri = FileProvider.getUriForFile(
                this,
                "${applicationContext.packageName}.fileprovider",
                file,
            )
            val intent = Intent(android.provider.MediaStore.ACTION_IMAGE_CAPTURE).apply {
                putExtra(android.provider.MediaStore.EXTRA_OUTPUT, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION)
            }
            startActivityForResult(intent, cameraRequestCode)
        } catch (error: Exception) {
            finishRequest()
            result.error("camera_unavailable", "No se pudo abrir la cámara.", error.message)
        }
    }

    @Deprecated("Deprecated in Android, retained for Flutter activity result compatibility")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != galleryRequestCode && requestCode != cameraRequestCode) return

        val result = pendingResult ?: return
        if (resultCode != Activity.RESULT_OK) {
            result.success(null)
            finishRequest()
            return
        }
        val uri = if (requestCode == galleryRequestCode) {
            data?.data
        } else {
            cameraFile?.let { Uri.fromFile(it) }
        }
        if (uri == null) {
            result.error("photo_read_failed", "No se encontró la fotografía.", null)
            finishRequest()
            return
        }

        // Leer, decodificar y comprimir puede tardar: se hace fuera del hilo
        // principal y la respuesta a Flutter vuelve al hilo principal.
        photoExecutor.execute {
            val outcome = try {
                val bytes = contentResolver.openInputStream(uri)?.use { it.readBytes() }
                    ?: throw IllegalStateException("No se pudo leer la fotografía.")
                if (bytes.isEmpty()) {
                    throw IllegalStateException("La fotografía seleccionada está vacía.")
                }
                Result.success(PhotoProcessor.process(bytes))
            } catch (error: Throwable) {
                Result.failure(error)
            }
            runOnUiThread {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = { error ->
                        val message = if (error is OutOfMemoryError) {
                            "La foto es demasiado grande para procesarla."
                        } else {
                            "No se pudo procesar la fotografía."
                        }
                        result.error("photo_read_failed", message, error.message)
                    },
                )
                finishRequest()
            }
        }
    }

    override fun onDestroy() {
        photoExecutor.shutdown()
        super.onDestroy()
    }

    private fun finishRequest() {
        pendingResult = null
        cameraFile?.delete()
        cameraFile = null
    }
}

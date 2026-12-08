package com.annie.annie_mobile

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.media.ExifInterface
import android.os.Build
import java.io.ByteArrayInputStream
import java.io.ByteArrayOutputStream
import kotlin.math.max
import kotlin.math.roundToInt

/**
 * Prepara una foto de prenda antes de enviarla a Flutter:
 * corrige la orientación EXIF y genera dos imágenes comprimidas
 * (`display` ≈1280 px y `thumb` ≈400 px de lado largo).
 *
 * Usa WebP con pérdida en Android 11+ (≈30 % menos que JPEG con la misma
 * calidad visual) y JPEG en versiones anteriores. Flutter reconoce el
 * formato por los primeros bytes, así que no hace falta enviarlo aparte.
 *
 * Así la foto original de la cámara (3–12 MB) nunca se guarda ni se envía
 * completa a Dart.
 */
object PhotoProcessor {
    private const val DISPLAY_MAX_SIDE = 1280
    private const val THUMB_MAX_SIDE = 400
    private const val DISPLAY_QUALITY = 80
    private const val THUMB_QUALITY = 75

    fun process(original: ByteArray): Map<String, Any> {
        val orientation = readOrientation(original)
        val display = decodeScaled(original, DISPLAY_MAX_SIDE)
            .let { applyOrientation(it, orientation) }
            .let { flattenTransparency(it) }
        try {
            val thumb = scaleToMaxSide(display, THUMB_MAX_SIDE)
            try {
                return mapOf(
                    "display" to compress(display, DISPLAY_QUALITY),
                    "thumb" to compress(thumb, THUMB_QUALITY),
                    "width" to display.width,
                    "height" to display.height,
                )
            } finally {
                if (thumb !== display) thumb.recycle()
            }
        } finally {
            display.recycle()
        }
    }

    private fun readOrientation(bytes: ByteArray): Int {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.N) {
            return ExifInterface.ORIENTATION_NORMAL
        }
        return try {
            ExifInterface(ByteArrayInputStream(bytes)).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        } catch (_: Exception) {
            ExifInterface.ORIENTATION_NORMAL
        }
    }

    /** Decodifica reduciendo con `inSampleSize` para no cargar la foto completa en memoria. */
    private fun decodeScaled(bytes: ByteArray, maxSide: Int): Bitmap {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeByteArray(bytes, 0, bytes.size, bounds)
        val longest = max(bounds.outWidth, bounds.outHeight)
        if (longest <= 0) throw IllegalStateException("El archivo no es una imagen válida.")

        var sample = 1
        while (longest / (sample * 2) >= maxSide) sample *= 2

        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        val decoded = BitmapFactory.decodeByteArray(bytes, 0, bytes.size, options)
            ?: throw IllegalStateException("No se pudo decodificar la imagen.")
        return scaleToMaxSide(decoded, maxSide).also { if (it !== decoded) decoded.recycle() }
    }

    private fun scaleToMaxSide(source: Bitmap, maxSide: Int): Bitmap {
        val longest = max(source.width, source.height)
        if (longest <= maxSide) return source
        val ratio = maxSide.toFloat() / longest
        return Bitmap.createScaledBitmap(
            source,
            max(1, (source.width * ratio).roundToInt()),
            max(1, (source.height * ratio).roundToInt()),
            true,
        )
    }

    private fun applyOrientation(source: Bitmap, orientation: Int): Bitmap {
        val matrix = Matrix()
        when (orientation) {
            ExifInterface.ORIENTATION_ROTATE_90 -> matrix.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> matrix.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> matrix.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> matrix.preScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> matrix.preScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                matrix.postRotate(90f)
                matrix.preScale(-1f, 1f)
            }
            ExifInterface.ORIENTATION_TRANSVERSE -> {
                matrix.postRotate(270f)
                matrix.preScale(-1f, 1f)
            }
            else -> return source
        }
        val rotated = Bitmap.createBitmap(source, 0, 0, source.width, source.height, matrix, true)
        if (rotated !== source) source.recycle()
        return rotated
    }

    /**
     * Los PNG de la galería se ponen sobre fondo blanco: JPEG no admite
     * transparencia y en WebP el canal alfa solo añadiría peso.
     */
    private fun flattenTransparency(source: Bitmap): Bitmap {
        if (!source.hasAlpha()) return source
        val opaque = Bitmap.createBitmap(source.width, source.height, Bitmap.Config.ARGB_8888)
        Canvas(opaque).apply {
            drawColor(Color.WHITE)
            drawBitmap(source, 0f, 0f, null)
        }
        source.recycle()
        return opaque
    }

    private fun compress(bitmap: Bitmap, quality: Int): ByteArray {
        val format = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Bitmap.CompressFormat.WEBP_LOSSY
        } else {
            Bitmap.CompressFormat.JPEG
        }
        return ByteArrayOutputStream().use { out ->
            if (!bitmap.compress(format, quality, out)) {
                throw IllegalStateException("No se pudo comprimir la imagen.")
            }
            out.toByteArray()
        }
    }
}

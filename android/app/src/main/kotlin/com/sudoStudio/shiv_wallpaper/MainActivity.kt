package com.sudoStudio.shiv_wallpaper

import android.app.WallpaperManager
import android.content.ComponentName
import android.content.ContentValues
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Rect
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.view.WindowMetrics
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import kotlin.math.max

class MainActivity : FlutterActivity() {
    private var pendingLiveResult: MethodChannel.Result? = null
    private var liveWasOurs = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.sudoStudio.shiv_wallpaper/wallpaper"
        ).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "setWallpaper" -> {
                        val path = call.argument<String>("path") ?: ""
                        val location = call.argument<Int>("location") ?: 3
                        val source = BitmapFactory.decodeFile(File(path).absolutePath)
                            ?: throw IllegalStateException("Unable to decode wallpaper")
                        val (screenWidth, screenHeight) = screenSize()
                        val cropped = centerCrop(source, screenWidth, screenHeight)
                        val manager = WallpaperManager.getInstance(applicationContext)
                        manager.suggestDesiredDimensions(screenWidth, screenHeight)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            val flags = when (location) {
                                1 -> WallpaperManager.FLAG_SYSTEM
                                2 -> WallpaperManager.FLAG_LOCK
                                else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                            }
                            manager.setBitmap(
                                cropped,
                                Rect(0, 0, screenWidth, screenHeight),
                                true,
                                flags,
                            )
                        } else {
                            manager.setBitmap(cropped)
                        }
                        result.success(true)
                    }
                    "setLiveWallpaper" -> {
                        val path = call.argument<String>("path") ?: ""
                        ShivaLiveWallpaperService.storePending(applicationContext, File(path))
                        pendingLiveResult = result
                        liveWasOurs = WallpaperManager.getInstance(this)
                            .wallpaperInfo?.component?.className ==
                            ShivaLiveWallpaperService::class.java.name
                        val intent = Intent(WallpaperManager.ACTION_CHANGE_LIVE_WALLPAPER).apply {
                            putExtra(
                                WallpaperManager.EXTRA_LIVE_WALLPAPER_COMPONENT,
                                ComponentName(
                                    applicationContext,
                                    ShivaLiveWallpaperService::class.java,
                                ),
                            )
                        }
                        startActivityForResult(intent, LIVE_WALLPAPER_REQUEST)
                    }
                    "saveToPhotos" -> {
                        val path = call.argument<String>("path") ?: ""
                        val file = File(path)
                        val values = ContentValues().apply {
                            put(MediaStore.Images.Media.DISPLAY_NAME, file.name)
                            put(MediaStore.Images.Media.MIME_TYPE, "image/jpeg")
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                                put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/ShivaSanctum")
                            }
                        }
                        val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                        if (uri == null) {
                            result.error("SAVE", "Unable to create media store entry", null)
                            return@setMethodCallHandler
                        }
                        contentResolver.openOutputStream(uri).use { output ->
                            FileInputStream(file).use { input -> input.copyTo(output!!) }
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: Exception) {
                result.error("WALLPAPER", error.message, null)
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != LIVE_WALLPAPER_REQUEST) return
        val ours = WallpaperManager.getInstance(this).wallpaperInfo?.component?.className ==
            ShivaLiveWallpaperService::class.java.name
        val confirmed = resultCode == RESULT_OK || (!liveWasOurs && ours)
        if (confirmed) {
            ShivaLiveWallpaperService.commitPending(applicationContext)
        } else {
            ShivaLiveWallpaperService.discardPending(applicationContext)
        }
        pendingLiveResult?.success(confirmed)
        pendingLiveResult = null
    }

    private fun screenSize(): Pair<Int, Int> {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val metrics: WindowMetrics = windowManager.currentWindowMetrics
            metrics.bounds.width() to metrics.bounds.height()
        } else {
            val metrics = resources.displayMetrics
            metrics.widthPixels to metrics.heightPixels
        }
    }

    private fun centerCrop(source: Bitmap, targetWidth: Int, targetHeight: Int): Bitmap {
        val scale = max(
            targetWidth.toFloat() / source.width.toFloat(),
            targetHeight.toFloat() / source.height.toFloat(),
        )
        val scaledWidth = max(targetWidth, (source.width * scale).toInt())
        val scaledHeight = max(targetHeight, (source.height * scale).toInt())
        val scaled = Bitmap.createScaledBitmap(source, scaledWidth, scaledHeight, true)
        val left = ((scaledWidth - targetWidth) / 2).coerceAtLeast(0)
        val top = ((scaledHeight - targetHeight) / 2).coerceAtLeast(0)
        val width = targetWidth.coerceAtMost(scaled.width - left)
        val height = targetHeight.coerceAtMost(scaled.height - top)
        return Bitmap.createBitmap(scaled, left, top, width, height)
    }

    companion object {
        private const val LIVE_WALLPAPER_REQUEST = 7108
    }
}

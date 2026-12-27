package com.sudoStudio.shiv_wallpaper

import android.app.WallpaperManager
import android.content.ComponentName
import android.content.ContentValues
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Rect
import android.os.Build
import android.os.Bundle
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
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        restoreLiveRequestState()
    }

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
                        if (pendingLiveResult != null || liveRequestActive) {
                            result.error(
                                "LIVE_BUSY",
                                "A live wallpaper request is already in progress",
                                null,
                            )
                            return@setMethodCallHandler
                        }
                        try {
                            val path = call.argument<String>("path") ?: ""
                            ShivaLiveWallpaperService.storePending(applicationContext, File(path))
                            pendingLiveResult = result
                            liveWasOurs = isOurLiveWallpaper()
                            liveRequestActive = true
                            persistLiveRequestState()
                            if (liveWasOurs) {
                                ShivaLiveWallpaperService.commitPending(applicationContext)
                            }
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
                        } catch (error: Exception) {
                            abortLiveRequest()
                            result.error("WALLPAPER", error.message, null)
                        }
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
                if (call.method == "setLiveWallpaper" && pendingLiveResult === result) {
                    abortLiveRequest()
                }
                result.error("WALLPAPER", error.message, null)
            }
        }
    }

    override fun onResume() {
        super.onResume()
        restoreLiveRequestState()
        if (liveRequestActive && pendingLiveResult == null) {
            val ours = isOurLiveWallpaper()
            if (ours) {
                ShivaLiveWallpaperService.commitPending(applicationContext)
            } else {
                ShivaLiveWallpaperService.discardPending(applicationContext)
            }
            liveRequestActive = false
            liveWasOurs = false
            persistLiveRequestState()
        } else if (!liveRequestActive) {
            ShivaLiveWallpaperService.discardPending(applicationContext)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != LIVE_WALLPAPER_REQUEST) return
        restoreLiveRequestState()
        val ours = isOurLiveWallpaper()
        val confirmed = if (liveWasOurs) {
            ours
        } else {
            resultCode == RESULT_OK || ours
        }
        if (confirmed) {
            ShivaLiveWallpaperService.commitPending(applicationContext)
        } else {
            ShivaLiveWallpaperService.discardPending(applicationContext)
        }
        finishLiveRequest(confirmed)
    }

    private fun abortLiveRequest() {
        ShivaLiveWallpaperService.discardPending(applicationContext)
        pendingLiveResult = null
        liveRequestActive = false
        liveWasOurs = false
        persistLiveRequestState()
    }

    private fun isOurLiveWallpaper(): Boolean {
        return WallpaperManager.getInstance(this).wallpaperInfo?.component?.className ==
            ShivaLiveWallpaperService::class.java.name
    }

    private fun persistLiveRequestState() {
        getSharedPreferences(LIVE_PREFS, MODE_PRIVATE).edit()
            .putBoolean(KEY_REQUEST_ACTIVE, liveRequestActive)
            .putBoolean(KEY_WAS_OURS, liveWasOurs)
            .apply()
    }

    private fun restoreLiveRequestState() {
        val prefs = getSharedPreferences(LIVE_PREFS, MODE_PRIVATE)
        if (prefs.getBoolean(KEY_REQUEST_ACTIVE, false)) {
            liveRequestActive = true
            liveWasOurs = prefs.getBoolean(KEY_WAS_OURS, false)
        }
    }

    private fun finishLiveRequest(success: Boolean) {
        pendingLiveResult?.success(success)
        pendingLiveResult = null
        liveRequestActive = false
        liveWasOurs = false
        persistLiveRequestState()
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
        private const val LIVE_PREFS = "shiva_live_wallpaper"
        private const val KEY_REQUEST_ACTIVE = "request_active"
        private const val KEY_WAS_OURS = "was_ours"

        private var pendingLiveResult: MethodChannel.Result? = null
        private var liveWasOurs = false
        private var liveRequestActive = false
    }
}

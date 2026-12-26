package com.sudoStudio.shiv_wallpaper

import android.app.WallpaperManager
import android.content.ContentValues
import android.graphics.BitmapFactory
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream

class MainActivity : FlutterActivity() {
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
                        val bitmap = BitmapFactory.decodeFile(File(path).absolutePath)
                        val manager = WallpaperManager.getInstance(applicationContext)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                            val flags = when (location) {
                                1 -> WallpaperManager.FLAG_SYSTEM
                                2 -> WallpaperManager.FLAG_LOCK
                                else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                            }
                            manager.setBitmap(bitmap, null, true, flags)
                        } else {
                            manager.setBitmap(bitmap)
                        }
                        result.success(true)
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
}

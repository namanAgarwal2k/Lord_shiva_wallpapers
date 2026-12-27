package com.sudoStudio.shiv_wallpaper

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.os.Handler
import android.os.Looper
import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder
import java.io.File
import java.lang.ref.WeakReference
import kotlin.math.cos
import kotlin.math.max
import kotlin.math.sin

class ShivaLiveWallpaperService : WallpaperService() {
    override fun onCreateEngine(): Engine = ShivaEngine()

    inner class ShivaEngine : Engine() {
        private val handler = Handler(Looper.getMainLooper())
        private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        private val gold = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            color = Color.parseColor("#D4AF37")
            style = Paint.Style.FILL
        }
        private var visible = false
        private var frame = 0
        private var bitmap: Bitmap? = null

        private val drawFrame = object : Runnable {
            override fun run() {
                draw()
                if (visible) {
                    handler.postDelayed(this, 33L)
                }
            }
        }

        override fun onCreate(surfaceHolder: SurfaceHolder) {
            super.onCreate(surfaceHolder)
            register(this)
            if (!isPreviewActive(applicationContext)) {
                discardPending(applicationContext)
            }
        }

        override fun onDestroy() {
            unregister(this)
            handler.removeCallbacks(drawFrame)
            super.onDestroy()
        }

        override fun onVisibilityChanged(visible: Boolean) {
            this.visible = visible
            if (visible) {
                reload()
                handler.post(drawFrame)
            } else {
                handler.removeCallbacks(drawFrame)
            }
        }

        override fun onSurfaceDestroyed(holder: SurfaceHolder) {
            super.onSurfaceDestroyed(holder)
            visible = false
            handler.removeCallbacks(drawFrame)
        }

        fun requestReload() {
            handler.post {
                reload()
                if (visible) {
                    draw()
                }
            }
        }

        private fun reload() {
            val pending = pendingFile(applicationContext)
            val usePending = isPreviewActive(applicationContext) && pending.exists()
            val file = if (usePending) pending else imageFile(applicationContext)
            bitmap = if (file.exists()) BitmapFactory.decodeFile(file.absolutePath) else null
        }

        private fun draw() {
            val holder = surfaceHolder
            var canvas: Canvas? = null
            try {
                canvas = holder.lockCanvas()
                if (canvas == null) return
                canvas.drawColor(Color.parseColor("#050508"))
                val image = bitmap
                if (image != null) {
                    val dest = centerCropRect(image.width, image.height, canvas.width, canvas.height)
                    canvas.drawBitmap(image, null, dest, paint)
                }
                drawAura(canvas)
                drawParticles(canvas)
            } finally {
                if (canvas != null) {
                    holder.unlockCanvasAndPost(canvas)
                }
            }
            frame += 1
        }

        private fun drawAura(canvas: Canvas) {
            val breath = 0.5f + 0.5f * sin(frame / 28.0).toFloat()
            gold.alpha = (40 + breath * 50).toInt()
            canvas.drawCircle(
                canvas.width * 0.5f,
                canvas.height * 0.36f,
                canvas.width * (0.28f + breath * 0.05f),
                gold,
            )
        }

        private fun drawParticles(canvas: Canvas) {
            gold.alpha = 180
            for (i in 0 until 18) {
                val x = ((i * 97) % max(canvas.width, 1)).toFloat()
                val y = ((frame * (2 + i % 3) + i * 53) % max(canvas.height, 1)).toFloat()
                val radius = 2.2f + (i % 3)
                canvas.drawCircle(x + cos((frame + i).toDouble()).toFloat() * 6f, y, radius, gold)
            }
        }

        private fun centerCropRect(srcW: Int, srcH: Int, dstW: Int, dstH: Int): Rect {
            val scale = max(dstW.toFloat() / srcW.toFloat(), dstH.toFloat() / srcH.toFloat())
            val scaledW = (srcW * scale).toInt()
            val scaledH = (srcH * scale).toInt()
            val left = (dstW - scaledW) / 2
            val top = (dstH - scaledH) / 2
            return Rect(left, top, left + scaledW, top + scaledH)
        }
    }

    companion object {
        private const val PREFS = "shiva_live_wallpaper"
        private const val KEY_PREVIEW_ACTIVE = "preview_active"
        private val engines = mutableListOf<WeakReference<ShivaEngine>>()

        fun imageFile(context: Context): File = File(context.filesDir, "live_wallpaper.jpg")

        fun pendingFile(context: Context): File = File(context.filesDir, "live_wallpaper_pending.jpg")

        fun storePending(context: Context, source: File) {
            source.copyTo(pendingFile(context), overwrite = true)
            setPreviewActive(context, true)
            notifyEngines()
        }

        fun commitPending(context: Context) {
            val pending = pendingFile(context)
            if (pending.exists()) {
                pending.copyTo(imageFile(context), overwrite = true)
                pending.delete()
            }
            setPreviewActive(context, false)
            notifyEngines()
        }

        fun discardPending(context: Context) {
            pendingFile(context).delete()
            setPreviewActive(context, false)
            notifyEngines()
        }

        fun isPreviewActive(context: Context): Boolean {
            return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getBoolean(KEY_PREVIEW_ACTIVE, false)
        }

        private fun setPreviewActive(context: Context, active: Boolean) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_PREVIEW_ACTIVE, active)
                .apply()
        }

        private fun register(engine: ShivaEngine) {
            engines.removeAll { it.get() == null }
            engines.add(WeakReference(engine))
        }

        private fun unregister(engine: ShivaEngine) {
            engines.removeAll { it.get() == null || it.get() === engine }
        }

        private fun notifyEngines() {
            engines.removeAll { it.get() == null }
            engines.forEach { it.get()?.requestReload() }
        }
    }
}

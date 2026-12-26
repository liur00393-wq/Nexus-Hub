package com.nexushub.oxide

import android.app.Service
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.os.IBinder
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import kotlin.math.abs

class OverlayService : Service() {
    private lateinit var wm: WindowManager
    private var bubble: TextView? = null
    private var panel: View? = null
    private lateinit var bubbleParams: WindowManager.LayoutParams

    private fun overlayType() = WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY

    override fun onCreate() {
        super.onCreate()
        wm = getSystemService(WINDOW_SERVICE) as WindowManager
        showBubble()
    }

    private fun showBubble() {
        bubble = TextView(this).apply {
            text = "NH 🎅"
            textSize = 16f
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.rgb(116, 65, 190))
            setPadding(18, 14, 18, 14)
        }
        bubbleParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            overlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP or Gravity.START; x = 18; y = 220 }

        bubble?.setOnTouchListener(object : View.OnTouchListener {
            var downX = 0f; var downY = 0f; var originX = 0; var originY = 0
            var dragged = false
            override fun onTouch(v: View, e: MotionEvent): Boolean {
                when (e.action) {
                    MotionEvent.ACTION_DOWN -> {
                        downX = e.rawX; downY = e.rawY
                        originX = bubbleParams.x; originY = bubbleParams.y
                        dragged = false
                        return true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val dx = (e.rawX - downX).toInt()
                        val dy = (e.rawY - downY).toInt()
                        if (abs(dx) + abs(dy) > 8) dragged = true
                        bubbleParams.x = originX + dx; bubbleParams.y = originY + dy
                        bubble?.let { wm.updateViewLayout(it, bubbleParams) }
                        return true
                    }
                    MotionEvent.ACTION_UP -> {
                        if (!dragged) togglePanel()
                        return true
                    }
                }
                return false
            }
        })
        wm.addView(bubble, bubbleParams)
    }

    private fun togglePanel() { if (panel == null) showPanel() else hidePanel() }

    private fun showPanel() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(18, 16, 18, 16)
            setBackgroundColor(Color.rgb(31, 20, 51))
        }
        root.addView(TextView(this).apply {
            text = "🎅 NEXUS HUB • OXIDE"
            textSize = 18f; typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE); setPadding(4, 4, 4, 14)
        })
        val scroll = ScrollView(this)
        val list = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
        val sections = listOf(
            "VISUAL" to "Заметки об объектах и ориентирах",
            "COMBAT" to "Настройки интерфейса и прицела",
            "FARM" to "Список ресурсов и маршрутов сбора",
            "LOOT" to "Чек-лист инвентаря",
            "RADAR" to "Ручные отметки на карте",
            "SETTINGS" to "Фиолетовая тема • версия 1.0"
        )
        sections.forEach { (name, description) ->
            list.addView(TextView(this).apply {
                text = "— $name —\n$description"
                textSize = 14f
                setTextColor(Color.rgb(226, 211, 255))
                setPadding(8, 12, 8, 12)
                setBackgroundColor(Color.rgb(48, 32, 72))
            })
        }
        scroll.addView(list)
        root.addView(scroll, LinearLayout.LayoutParams(-1, 520))
        root.addView(TextView(this).apply {
            text = "ЗАКРЫТЬ МЕНЮ"; gravity = Gravity.CENTER
            textSize = 14f; typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE); setPadding(12, 16, 12, 8)
            setOnClickListener { hidePanel() }
        })
        panel = root
        val params = WindowManager.LayoutParams(
            300, WindowManager.LayoutParams.WRAP_CONTENT, overlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.CENTER }
        wm.addView(panel, params)
    }

    private fun hidePanel() { panel?.let { wm.removeView(it) }; panel = null }

    override fun onDestroy() {
        hidePanel()
        bubble?.let { wm.removeView(it) }
        bubble = null
        super.onDestroy()
    }
    override fun onBind(intent: Intent?): IBinder? = null
}

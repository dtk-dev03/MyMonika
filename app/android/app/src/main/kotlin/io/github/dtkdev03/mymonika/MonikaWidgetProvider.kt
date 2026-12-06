// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0
package io.github.dtkdev03.mymonika

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Bundle
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetPlugin
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

/**
 * Monika on the home screen.
 * - Size follows the widget: small = just her, wide = her plus a bubble,
 *   big = the room with the textbox.
 * - Style "room" or "justMonika" (transparent, on the wallpaper).
 * - Her line: off, shown for a while, or always (set in the app).
 * - Tapping her gives a short reaction; tapping elsewhere opens the app.
 * - Automatically dimmer at night.
 */
class MonikaWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (id in appWidgetIds) {
            val opts = appWidgetManager.getAppWidgetOptions(id)
            appWidgetManager.updateAppWidget(id, build(context, widgetData, opts))
        }
        scheduleTextEnd(context, widgetData)
    }

    override fun onAppWidgetOptionsChanged(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int,
        newOptions: Bundle,
    ) {
        val data = HomeWidgetPlugin.getData(context)
        appWidgetManager.updateAppWidget(appWidgetId, build(context, data, newOptions))
    }

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_TAP -> {
                val data = HomeWidgetPlugin.getData(context)
                val lines = try {
                    JSONArray(data.getString("tapLines", "[]"))
                } catch (e: Exception) {
                    JSONArray()
                }
                if (lines.length() > 0) {
                    val line = lines.getString((0 until lines.length()).random())
                    val seconds = num(data, "widgetSeconds", 30L)
                    data.edit()
                        .putString("line", line)
                        .putLong("lineUntil", System.currentTimeMillis() + seconds * 1000L)
                        .putBoolean("tapShow", true)
                        .apply()
                }
                refreshAll(context)
            }
            ACTION_REFRESH -> refreshAll(context)
            else -> super.onReceive(context, intent)
        }
    }

    private fun refreshAll(context: Context) {
        val mgr = AppWidgetManager.getInstance(context)
        val ids = mgr.getAppWidgetIds(ComponentName(context, MonikaWidgetProvider::class.java))
        onUpdate(context, mgr, ids, HomeWidgetPlugin.getData(context))
    }

    private fun build(context: Context, data: SharedPreferences, opts: Bundle): RemoteViews {
        val w = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 110)
        val h = opts.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 110)
        val layout = when {
            w >= 220 && h >= 200 -> R.layout.monika_widget_large
            w >= 220 -> R.layout.monika_widget_wide
            else -> R.layout.monika_widget_small
        }
        val views = RemoteViews(context.packageName, layout)

        // Room or just Monika
        val justMonika = data.getString("style", "room") == "justMonika"
        val roomVis = if (justMonika) View.GONE else View.VISIBLE
        views.setViewVisibility(R.id.room_sky, roomVis)
        views.setViewVisibility(R.id.room_desk, roomVis)
        views.setInt(
            R.id.root, "setBackgroundResource",
            if (justMonika) android.R.color.transparent else R.drawable.widget_room,
        )

        // Sky for the time of day, dimmer at night
        val sky = data.getString("sky", "day")
        views.setInt(
            R.id.room_sky, "setBackgroundResource",
            when (sky) {
                "sunrise" -> R.drawable.sky_sunrise
                "sunset" -> R.drawable.sky_sunset
                "night" -> R.drawable.sky_night
                else -> R.drawable.sky_day
            },
        )
        views.setViewVisibility(R.id.dim, if (sky == "night" && !justMonika) View.VISIBLE else View.GONE)

        // Her line
        if (layout != R.layout.monika_widget_small) {
            val mode = data.getString("textMode", "off")
            val until = num(data, "lineUntil", 0L)
            val tapShow = data.getBoolean("tapShow", false)
            val visible = when {
                tapShow && System.currentTimeMillis() < until -> true
                mode == "always" -> true
                mode == "forAWhile" -> System.currentTimeMillis() < until
                else -> false
            }
            val line = data.getString("line", null)
            views.setViewVisibility(
                R.id.textbox_group,
                if (visible && !line.isNullOrEmpty()) View.VISIBLE else View.GONE,
            )
            if (line != null) views.setTextViewText(R.id.line, line)
        }

        // Taps: Monika reacts, the rest opens the app
        val tap = Intent(context, MonikaWidgetProvider::class.java).setAction(ACTION_TAP)
        views.setOnClickPendingIntent(
            R.id.monika,
            PendingIntent.getBroadcast(
                context, 1, tap,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            ),
        )
        views.setOnClickPendingIntent(
            R.id.root,
            HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
        )
        return views
    }

    /** Hide the line again when its time is up. */
    private fun scheduleTextEnd(context: Context, data: SharedPreferences) {
        val until = num(data, "lineUntil", 0L)
        val left = until - System.currentTimeMillis()
        if (left <= 0) {
            if (data.getBoolean("tapShow", false)) data.edit().putBoolean("tapShow", false).apply()
            return
        }
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pi = PendingIntent.getBroadcast(
            context, 2,
            Intent(context, MonikaWidgetProvider::class.java).setAction(ACTION_REFRESH),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        alarm.set(AlarmManager.ELAPSED_REALTIME, SystemClock.elapsedRealtime() + left + 500, pi)
    }

    /** Numbers from the app may arrive as Int or Long. */
    private fun num(data: SharedPreferences, key: String, def: Long): Long =
        try {
            data.getLong(key, def)
        } catch (e: ClassCastException) {
            data.getInt(key, def.toInt()).toLong()
        }

    companion object {
        const val ACTION_TAP = "io.github.dtkdev03.mymonika.WIDGET_TAP"
        const val ACTION_REFRESH = "io.github.dtkdev03.mymonika.WIDGET_REFRESH"
    }
}

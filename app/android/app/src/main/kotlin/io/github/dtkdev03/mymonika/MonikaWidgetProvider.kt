// MyMonika - Copyright (C) 2026 Timo Deckler (dtk-dev03) - GPL-3.0
package io.github.dtkdev03.mymonika

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/** Home-screen widget: Monika's spot, the sky and her latest line. */
class MonikaWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val sky = when (widgetData.getString("sky", "day")) {
            "sunrise" -> R.drawable.sky_sunrise
            "sunset" -> R.drawable.sky_sunset
            "night" -> R.drawable.sky_night
            else -> R.drawable.sky_day
        }
        val line = widgetData.getString("line", null)
            ?: context.getString(R.string.widget_default_line)

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.monika_widget).apply {
                setTextViewText(R.id.widget_line, line)
                setInt(R.id.widget_sky, "setBackgroundResource", sky)
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}

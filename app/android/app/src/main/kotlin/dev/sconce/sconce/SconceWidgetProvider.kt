package dev.sconce.sconce

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home-screen widget: the home's mode with Home / Away / Night, and the last alert.
 *
 * The app writes what it shows (keys "home", "mode", "modeLabel", "last"); this only draws it.
 * Every button opens the app, which changes the mode only after the app lock is passed.
 */
class SconceWidgetProvider : HomeWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    for (id in appWidgetIds) {
      val views = RemoteViews(context.packageName, R.layout.sconce_widget).apply {
        setTextViewText(R.id.widget_home, widgetData.getString("home", context.getString(R.string.widget_name)))
        setTextViewText(R.id.widget_mode, widgetData.getString("modeLabel", ""))
        setTextViewText(R.id.widget_last, widgetData.getString("last", ""))
        val mode = widgetData.getString("mode", "")
        setBoolean(R.id.widget_home_btn, "setEnabled", mode != "home")
        setBoolean(R.id.widget_away_btn, "setEnabled", mode != "away")
        setBoolean(R.id.widget_night_btn, "setEnabled", mode != "night")
        setOnClickPendingIntent(R.id.widget_root, open(context, "sconce://open"))
        setOnClickPendingIntent(R.id.widget_last, open(context, "sconce://last-event"))
        setOnClickPendingIntent(R.id.widget_home_btn, open(context, "sconce://mode/home"))
        setOnClickPendingIntent(R.id.widget_away_btn, open(context, "sconce://mode/away"))
        setOnClickPendingIntent(R.id.widget_night_btn, open(context, "sconce://mode/night"))
      }
      appWidgetManager.updateAppWidget(id, views)
    }
  }

  private fun open(context: Context, uri: String) =
      HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java, Uri.parse(uri))
}

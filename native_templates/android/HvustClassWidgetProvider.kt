package cn.hvust.campus.hvust_class

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class HvustClassWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.widget_hvust_class).apply {
                setTextViewText(
                    R.id.tv_widget_header,
                    widgetData.getString("widget_header", "海科课表 · 今日课程")
                )
                setTextViewText(
                    R.id.tv_widget_course,
                    widgetData.getString("next_course_name", "打开 App 同步本地课表")
                )
                setTextViewText(
                    R.id.tv_widget_location,
                    widgetData.getString("next_course_location", "海南科技职业大学")
                )
                setTextViewText(
                    R.id.tv_widget_time,
                    widgetData.getString("next_course_time", "纯本地离线展示")
                )
                setTextViewText(
                    R.id.tv_widget_countdown,
                    widgetData.getString("next_course_countdown", "今日无课")
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}

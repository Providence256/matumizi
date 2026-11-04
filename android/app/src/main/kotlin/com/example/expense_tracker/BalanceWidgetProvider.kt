package com.example.expense_tracker

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * Home screen widget: total balance and this month's spending, already
 * formatted by the app in the user's language (see home_widget_updater.dart).
 * Tapping it opens the app; "+" opens "Add transaction".
 */
class BalanceWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.balance_widget).apply {
                setTextViewText(
                    R.id.widget_label,
                    widgetData.getString("label", null) ?: context.getString(R.string.widget_label),
                )
                setTextViewText(R.id.widget_balance, widgetData.getString("balance", null) ?: "—")
                setTextViewText(
                    R.id.widget_month,
                    widgetData.getString("month", null) ?: context.getString(R.string.widget_open_app),
                )
                setContentDescription(
                    R.id.widget_add,
                    widgetData.getString("add", null) ?: context.getString(R.string.widget_add),
                )
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
                setOnClickPendingIntent(
                    R.id.widget_add,
                    HomeWidgetLaunchIntent.getActivity(
                        context,
                        MainActivity::class.java,
                        Uri.parse("expensetracker://add"),
                    ),
                )
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}

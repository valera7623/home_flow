package com.homeflow.home_flow

import android.app.ActivityOptions
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.os.Build
import android.util.Log
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Calendar

/// Виджет рабочего стола: зона недели, шаги сегодня и вход в таймер.
/// Данные лежат в памяти home_widget и читаются даже когда приложение закрыто
/// или принудительно остановлено. Битые ключи не роняют обновление.
class HomeDeskWidget : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            try {
                render(context, appWidgetManager, widgetId, widgetData)
            } catch (error: Exception) {
                Log.w(TAG, "Не удалось обновить виджет $widgetId", error)
                try {
                    renderFallback(context, appWidgetManager, widgetId)
                } catch (ignored: Exception) {
                    Log.w(TAG, "Запасной виджет тоже не записался", ignored)
                }
            }
        }
    }

    private fun render(
        context: Context,
        appWidgetManager: AppWidgetManager,
        widgetId: Int,
        widgetData: SharedPreferences,
    ) {
        val views = RemoteViews(context.packageName, R.layout.home_desk_widget)
        val sameDay = readString(widgetData, "day_key", "") == todayKey()
        val steps = if (sameDay) {
            readString(widgetData, "steps_label", "0 из 5")
        } else {
            // Новый день без открытия приложения: полоска начинается сначала.
            readString(widgetData, "steps_zero", "0 из 5")
        }
        val progress = if (sameDay) {
            widgetData.getInt("progress", 0).coerceIn(0, 100)
        } else {
            0
        }

        views.setTextViewText(
            R.id.caption,
            readString(widgetData, "caption", "Зона недели"),
        )
        views.setTextViewText(
            R.id.zone_name,
            readString(widgetData, "zone_name", "Прихожая"),
        )
        views.setTextViewText(R.id.steps_label, steps)
        views.setTextViewText(
            R.id.timer_button,
            readString(widgetData, "timer_label", "15 минут"),
        )
        views.setProgressBar(R.id.day_progress, 100, progress, false)

        // Вся карточка открывает «Сегодня», кнопка — сразу таймер на 15 минут.
        views.setOnClickPendingIntent(
            R.id.widget_root,
            launch(context, Uri.parse("homeflow://home"), widgetId),
        )
        views.setOnClickPendingIntent(
            R.id.timer_button,
            launch(context, Uri.parse("homeflow://timer"), widgetId + 10_000),
        )
        appWidgetManager.updateAppWidget(widgetId, views)
    }

    private fun renderFallback(
        context: Context,
        appWidgetManager: AppWidgetManager,
        widgetId: Int,
    ) {
        val views = RemoteViews(context.packageName, R.layout.home_desk_widget)
        views.setTextViewText(R.id.caption, "Зона недели")
        views.setTextViewText(R.id.zone_name, "Дом")
        views.setTextViewText(R.id.steps_label, "0 из 5")
        views.setTextViewText(R.id.timer_button, "15 минут")
        views.setProgressBar(R.id.day_progress, 100, 0, false)
        views.setOnClickPendingIntent(
            R.id.widget_root,
            launch(context, Uri.parse("homeflow://home"), widgetId),
        )
        views.setOnClickPendingIntent(
            R.id.timer_button,
            launch(context, Uri.parse("homeflow://timer"), widgetId + 10_000),
        )
        appWidgetManager.updateAppWidget(widgetId, views)
    }

    private fun readString(
        data: SharedPreferences,
        key: String,
        fallback: String,
    ): String {
        return try {
            val value = data.getString(key, fallback)
            if (value.isNullOrBlank()) fallback else value
        } catch (_: ClassCastException) {
            // Ключ могли записать другим типом — не падаем.
            fallback
        } catch (_: Exception) {
            fallback
        }
    }

    private fun launch(context: Context, uri: Uri, requestCode: Int): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = HomeWidgetLaunchIntent.HOME_WIDGET_LAUNCH_ACTION
            data = uri
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP)
        }
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= 23) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }
        if (Build.VERSION.SDK_INT < 34) {
            return PendingIntent.getActivity(context, requestCode, intent, flags)
        }
        // С Android 14 клик с рабочего стола нужно явно разрешить как действие человека.
        val options = ActivityOptions.makeBasic()
        if (Build.VERSION.SDK_INT >= 35) {
            options.setPendingIntentCreatorBackgroundActivityStartMode(
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED,
            )
        } else {
            options.pendingIntentBackgroundActivityStartMode =
                ActivityOptions.MODE_BACKGROUND_ACTIVITY_START_ALLOWED
        }
        return PendingIntent.getActivity(context, requestCode, intent, flags, options.toBundle())
    }

    private fun todayKey(): String {
        val calendar = Calendar.getInstance()
        return "%04d-%02d-%02d".format(
            calendar.get(Calendar.YEAR),
            calendar.get(Calendar.MONTH) + 1,
            calendar.get(Calendar.DAY_OF_MONTH),
        )
    }

    companion object {
        private const val TAG = "HomeDeskWidget"
    }
}

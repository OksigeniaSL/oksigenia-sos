package com.oksigenia.oksigenia_sos.widgets

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.BatteryManager
import android.os.Build
import android.widget.RemoteViews
import com.oksigenia.oksigenia_sos.MainActivity
import com.oksigenia.oksigenia_sos.R

class StatusWidget : AppWidgetProvider() {

    companion object {
        private const val ACTION_TICK = "com.oksigenia.oksigenia_sos.widget.STATUS_TICK"
        private const val FLUTTER_PREFS = "FlutterSharedPreferences"
        // Flutter's shared_preferences plugin prefixes string keys with "flutter.".
        private const val KEY_FALL = "flutter.fall_detection_enabled"
        private const val KEY_INACTIVITY = "flutter.inactivity_monitor_enabled"
        private const val KEY_LIVE_TRACKING = "flutter.live_tracking_enabled"
        private const val KEY_ALARM_ACTIVE = "flutter.is_alarm_active"
        private const val KEY_SENTINEL_STATE = "flutter.widget_sentinel_state"
        private const val KEY_PROFILE = "flutter.activity_profile"
        private const val KEY_INACTIVITY_LIMIT = "flutter.inactivity_time"
        private const val KEY_PAUSED_UNTIL = "flutter.paused_until"
        private const val TICK_INTERVAL_MS = 60_000L
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        appWidgetIds.forEach { id -> renderWidget(context, appWidgetManager, id) }
    }

    override fun onEnabled(context: Context) {
        super.onEnabled(context)
        scheduleTick(context)
    }

    override fun onDisabled(context: Context) {
        super.onDisabled(context)
        cancelTick(context)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_TICK) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, StatusWidget::class.java))
            ids.forEach { id -> renderWidget(context, manager, id) }
            scheduleTick(context)
        }
    }

    private fun profileHasImpactDetection(profile: String): Boolean =
        profile !in setOf("paragliding", "kayak", "equitation")

    private fun renderWidget(context: Context, manager: AppWidgetManager, id: Int) {
        val views = RemoteViews(context.packageName, R.layout.widget_status)
        val prefs = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)

        val fallActive = prefs.getBoolean(KEY_FALL, false)
        val inactivityActive = prefs.getBoolean(KEY_INACTIVITY, false)
        val liveTrackingActive = prefs.getBoolean(KEY_LIVE_TRACKING, false)
        // Profiles without impact detection ignore the fall switch: it must not
        // count as protection here either (keep in step with activity_profile.dart).
        val fallEffective = fallActive && profileHasImpactDetection(
            prefs.getString(KEY_PROFILE, "trekking") ?: "trekking")
        val monitoringActive = fallEffective || inactivityActive
        val alarmActive = prefs.getBoolean(KEY_ALARM_ACTIVE, false)
        val sentinelState = prefs.getString(KEY_SENTINEL_STATE, "green") ?: "green"
        val profileName = prefs.getString(KEY_PROFILE, "trekking") ?: "trekking"
        // Flutter shared_preferences stores Dart int as Long on Android.
        val inactivityLimitSec = try {
            prefs.getLong(KEY_INACTIVITY_LIMIT, 3600L).toInt()
        } catch (_: ClassCastException) {
            prefs.getInt(KEY_INACTIVITY_LIMIT, 3600)
        }

        // Profile name, localized through res/values*/strings.xml
        val profileLabel = humanProfile(context, profileName)
        views.setTextViewText(R.id.status_profile, profileLabel)

        val pausedUntil = try {
            prefs.getLong(KEY_PAUSED_UNTIL, 0L)
        } catch (_: ClassCastException) {
            prefs.getInt(KEY_PAUSED_UNTIL, 0).toLong()
        }
        val paused = monitoringActive && pausedUntil > System.currentTimeMillis()

        // The status band in small (DESIGN.md §4): the state's colour, its icon
        // and its word, in the state's dark ink. Red only while an alarm sounds.
        val statusText = when {
            alarmActive -> context.getString(R.string.widget_status_alarm)
            !monitoringActive -> context.getString(R.string.widget_status_off)
            paused -> context.getString(R.string.widget_status_paused)
            sentinelState == "yellow" -> context.getString(R.string.widget_status_yellow)
            sentinelState == "orange" -> context.getString(R.string.widget_status_orange)
            else -> context.getString(R.string.widget_status_active)
        }
        val (bg, icon, ink) = when {
            alarmActive -> Triple(R.drawable.widget_bg_alarm, R.drawable.ic_widget_unprotected, 0xFFFFFFFF.toInt())
            !monitoringActive -> Triple(R.drawable.widget_bg_unprotected, R.drawable.ic_widget_unprotected, 0xFF241800.toInt())
            paused -> Triple(R.drawable.widget_bg_paused, R.drawable.ic_widget_paused, 0xFF001E33.toInt())
            else -> Triple(R.drawable.widget_bg_protected, R.drawable.ic_widget_protected, 0xFF00210C.toInt())
        }
        views.setInt(R.id.status_root, "setBackgroundResource", bg)
        views.setImageViewResource(R.id.status_dot, icon)
        views.setInt(R.id.status_dot, "setColorFilter", ink)
        for (v in intArrayOf(R.id.status_profile, R.id.status_battery, R.id.status_text, R.id.status_modes)) {
            views.setTextColor(v, ink)
        }
        views.setTextViewText(R.id.status_text, statusText)

        // Active modes line: "Falls and 1 h of inactivity", "Falls, 1 h of
        // inactivity and live tracking". Joined with the language's "and", not a middle
        // dot (Jujol, 29-11: AI tells list); the modes after the first in lower
        // case, except in German, whose nouns keep their capital.
        val parts = mutableListOf<String>()
        if (fallEffective) parts.add(context.getString(R.string.widget_mode_fall))
        if (inactivityActive) {
            parts.add(
                context.getString(R.string.widget_mode_inactivity_fmt, formatDuration(inactivityLimitSec))
            )
        }
        if (liveTrackingActive) parts.add(context.getString(R.string.widget_mode_tracking))
        val locale = java.util.Locale.getDefault()
        val later = { s: String ->
            if (locale.language == "de") s else s.replaceFirstChar { it.lowercase(locale) }
        }
        val modesText = when (parts.size) {
            0 -> context.getString(R.string.widget_modes_none)
            1 -> parts[0]
            // Spanish says "e" before "inactividad", "y" before the rest.
            2 -> context.getString(
                if (fallEffective && inactivityActive) R.string.widget_modes_and_inactivity
                else R.string.widget_modes_two,
                parts[0], later(parts[1]))
            else -> context.getString(R.string.widget_modes_three, parts[0], later(parts[1]), later(parts[2]))
        }
        views.setTextViewText(R.id.status_modes, modesText)

        // Battery
        val battery = readBattery(context)
        val batteryText = if (battery >= 0) "$battery %" else "—"
        views.setTextViewText(R.id.status_battery, batteryText)

        // Tap → open app
        val openAppIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val pendingFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        val pendingIntent = PendingIntent.getActivity(context, id, openAppIntent, pendingFlags)
        views.setOnClickPendingIntent(R.id.status_root, pendingIntent)

        manager.updateAppWidget(id, views)
    }

    // Keys are the ActivityProfile enum names stored by Dart (activity_profile.dart).
    private fun humanProfile(context: Context, raw: String): String {
        val (icon, nameRes) = when (raw) {
            "trekking" -> "🥾" to R.string.widget_profile_trekking
            "running" -> "🏃" to R.string.widget_profile_running
            "trailMtb" -> "🚵" to R.string.widget_profile_trail_mtb
            "mountaineering" -> "🧗" to R.string.widget_profile_mountaineering
            "paragliding" -> "🪂" to R.string.widget_profile_paragliding
            "kayak" -> "🛶" to R.string.widget_profile_kayak
            "equitation" -> "🐴" to R.string.widget_profile_equitation
            "professional" -> "👷" to R.string.widget_profile_professional
            else -> return raw.replaceFirstChar { it.uppercase() }
        }
        return "$icon ${context.getString(nameRes)}"
    }

    private fun formatDuration(seconds: Int): String {
        if (seconds <= 0) return "—"
        val minutes = seconds / 60
        return when {
            minutes < 60 -> "${minutes}m"
            minutes % 60 == 0 -> "${minutes / 60}h"
            else -> "${minutes / 60}h${minutes % 60}m"
        }
    }

    private fun readBattery(context: Context): Int = try {
        val bm = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
    } catch (_: Exception) { -1 }

    private fun tickPendingIntent(context: Context): PendingIntent {
        val intent = Intent(context, StatusWidget::class.java).apply { action = ACTION_TICK }
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        return PendingIntent.getBroadcast(context, 0, intent, flags)
    }

    private fun scheduleTick(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.set(
            AlarmManager.ELAPSED_REALTIME,
            android.os.SystemClock.elapsedRealtime() + TICK_INTERVAL_MS,
            tickPendingIntent(context)
        )
    }

    private fun cancelTick(context: Context) {
        val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        am.cancel(tickPendingIntent(context))
    }
}

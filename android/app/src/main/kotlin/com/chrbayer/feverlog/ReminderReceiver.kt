package com.chrbayer.feverlog

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.annotation.RequiresApi
import androidx.core.app.CoreComponentFactory
import com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
import org.json.JSONObject

/**
 * Shows a planned reminder and then takes away the older ones of the same
 * profile, which share its tag. Only then: should the phone hold back a
 * repetition, the one before is still there.
 */
class ReminderReceiver : ScheduledNotificationReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        val details = intent.getStringExtra("notificationDetails") ?: return
        val shown = JSONObject(details)
        val tag = shown.optString("tag").ifEmpty { return }
        val id = shown.getInt("id")
        val manager = context.getSystemService(NotificationManager::class.java)
        for (other in manager.activeNotifications) {
            if (other.tag == tag && other.id != id) manager.cancel(tag, other.id)
        }
    }
}

/**
 * The plugin addresses its alarms to its own receiver by name, so this puts
 * ours in its place. Before Android 9 there is no such hook, and the older
 * reminders stay.
 */
@RequiresApi(Build.VERSION_CODES.P)
class ComponentFactory : CoreComponentFactory() {
    override fun instantiateReceiver(
        cl: ClassLoader,
        className: String,
        intent: Intent?,
    ): BroadcastReceiver =
        if (className == ScheduledNotificationReceiver::class.java.name) {
            ReminderReceiver()
        } else {
            super.instantiateReceiver(cl, className, intent)
        }
}

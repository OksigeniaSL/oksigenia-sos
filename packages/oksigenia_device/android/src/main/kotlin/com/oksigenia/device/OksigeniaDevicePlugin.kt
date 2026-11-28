package com.oksigenia.device

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Oksigenia SOS's own bridge to Android, for what the background service needs
 * and no published plugin offers. Registered in every engine (the UI and the
 * service), so Sylvia can call it with the app closed.
 *
 * - dndState: the Do Not Disturb filter in force and whether alarms get through.
 * - liftDnd / restoreDnd: on Android 14 and earlier, with the Do Not Disturb
 *   access the person granted, let alarms through while the alarm sounds and
 *   put back what was there. From Android 15 an app targeting SDK 35+ cannot
 *   change the Do Not Disturb the person set (the most restrictive wins).
 * - torch: the flash LED, which Do Not Disturb does not block. No permission.
 * - openDndSettings / openDndAccessSettings: the system screens.
 */
class OksigeniaDevicePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "oksigenia_device")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    private val nm: NotificationManager
        get() = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    private fun accessGranted(): Boolean =
        try { nm.isNotificationPolicyAccessGranted } catch (_: Exception) { false }

    /** Whether alarms get through the filter in force; null when unknown. */
    private fun alarmsAllowed(filter: Int): Boolean? = when (filter) {
        NotificationManager.INTERRUPTION_FILTER_ALL,
        NotificationManager.INTERRUPTION_FILTER_ALARMS -> true
        NotificationManager.INTERRUPTION_FILTER_NONE -> false
        NotificationManager.INTERRUPTION_FILTER_PRIORITY -> try {
            val policy = if (Build.VERSION.SDK_INT >= 30) nm.consolidatedNotificationPolicy
                else nm.notificationPolicy
            (policy.priorityCategories and NotificationManager.Policy.PRIORITY_CATEGORY_ALARMS) != 0
        } catch (_: Exception) { null }
        else -> null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "dndState" -> {
                val filter = try { nm.currentInterruptionFilter } catch (_: Exception) { 0 }
                result.success(mapOf(
                    "filter" to filter,
                    "alarmsAllowed" to alarmsAllowed(filter),
                    "sdk" to Build.VERSION.SDK_INT,
                    "access" to accessGranted(),
                ))
            }
            "liftDnd" -> {
                // Returns the filter it replaced, or null when it did nothing.
                if (Build.VERSION.SDK_INT > 34 || !accessGranted()) {
                    result.success(null)
                    return
                }
                try {
                    val filter = nm.currentInterruptionFilter
                    if (alarmsAllowed(filter) == false) {
                        nm.setInterruptionFilter(NotificationManager.INTERRUPTION_FILTER_ALARMS)
                        result.success(filter)
                    } else {
                        result.success(null)
                    }
                } catch (_: Exception) {
                    result.success(null)
                }
            }
            "restoreDnd" -> {
                // Only if the filter is still the one liftDnd set: the person may
                // have changed it meanwhile, and that choice stays.
                val previous = call.argument<Int>("filter")
                try {
                    if (previous != null && Build.VERSION.SDK_INT <= 34 && accessGranted() &&
                        nm.currentInterruptionFilter == NotificationManager.INTERRUPTION_FILTER_ALARMS) {
                        nm.setInterruptionFilter(previous)
                    }
                } catch (_: Exception) {}
                result.success(null)
            }
            "torch" -> {
                val on = call.argument<Boolean>("on") ?: false
                result.success(try {
                    val cm = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
                    val id = cm.cameraIdList.firstOrNull {
                        cm.getCameraCharacteristics(it)
                            .get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
                    }
                    if (id == null) false else { cm.setTorchMode(id, on); true }
                } catch (_: Exception) { false })
            }
            "openDndSettings" -> result.success(open(Settings.ACTION_ZEN_MODE_PRIORITY_SETTINGS) ||
                open(Settings.ACTION_SOUND_SETTINGS))
            "openDndAccessSettings" -> result.success(open(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS))
            else -> result.notImplemented()
        }
    }

    private fun open(action: String): Boolean = try {
        context.startActivity(Intent(action).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (_: Exception) { false }
}

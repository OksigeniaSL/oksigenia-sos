package com.oksigenia.device

import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.Uri
import android.os.BatteryManager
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
 * - keepAlive: the brand, and whether Android may pause the app when it is not
 *   used (Android 11+: it then takes away the permissions and stops alarms).
 * - battery: level and charging from the sticky ACTION_BATTERY_CHANGED, what the
 *   status bar shows. battery_plus asks the fuel gauge property instead, which
 *   some phones do not report and which `dumpsys battery set` does not reach,
 *   so the last-SMS rule could not be tested.
 * - openUnusedAppSettings / openBrandBatterySettings: the screens that keep it
 *   alive, the brand's own when it has one (26-11 study, B4-6), else the app's
 *   details. No permission.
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
            "battery" -> {
                val i = try {
                    context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
                } catch (_: Exception) { null }
                if (i == null) {
                    result.success(null)
                } else {
                    val level = i.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
                    val scale = i.getIntExtra(BatteryManager.EXTRA_SCALE, -1)
                    val status = i.getIntExtra(BatteryManager.EXTRA_STATUS, -1)
                    val plugged = i.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0)
                    result.success(mapOf(
                        "percent" to if (level >= 0 && scale > 0) level * 100 / scale else -1,
                        "charging" to (plugged != 0 ||
                            status == BatteryManager.BATTERY_STATUS_CHARGING ||
                            status == BatteryManager.BATTERY_STATUS_FULL),
                    ))
                }
            }
            "keepAlive" -> {
                // Exempt from "pause app activity if unused" (hibernation and
                // the auto-revoke of permissions). Before Android 11 there is none.
                val exempt = if (Build.VERSION.SDK_INT >= 30) {
                    try { @Suppress("DEPRECATION") context.packageManager.isAutoRevokeWhitelisted }
                    catch (_: Exception) { true }
                } else true
                result.success(mapOf(
                    "manufacturer" to Build.MANUFACTURER.lowercase(),
                    "unusedExempt" to exempt,
                    "sdk" to Build.VERSION.SDK_INT,
                ))
            }
            "openUnusedAppSettings" -> {
                val pkg = Uri.parse("package:" + context.packageName)
                result.success(
                    (Build.VERSION.SDK_INT >= 30 &&
                        open(Intent(Intent.ACTION_AUTO_REVOKE_PERMISSIONS, pkg))) ||
                        open(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, pkg)))
            }
            "openBrandBatterySettings" -> {
                val m = Build.MANUFACTURER.lowercase()
                val candidates = mutableListOf<Intent>()
                when {
                    m.contains("samsung") -> candidates += Intent("com.samsung.android.sm.ACTION_OPEN_CHECKABLE_LISTACTIVITY")
                        .setPackage("com.samsung.android.lool").putExtra("activity_type", 2)
                    m.contains("xiaomi") || m.contains("redmi") || m.contains("poco") -> candidates += component(
                        "com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity")
                    m.contains("huawei") || m.contains("honor") -> candidates += component(
                        "com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity")
                    m.contains("oppo") || m.contains("realme") || m.contains("oneplus") -> {
                        candidates += component("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity")
                        candidates += component("com.oneplus.security", "com.oneplus.security.chainlaunch.view.ChainLaunchAppListActivity")
                    }
                }
                // Everywhere else, and as the fallback: the app's own page,
                // where Battery › Unrestricted is.
                candidates += Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:" + context.packageName))
                result.success(candidates.any { open(it) })
            }
            else -> result.notImplemented()
        }
    }

    private fun open(action: String): Boolean = open(Intent(action))

    private fun open(intent: Intent): Boolean = try {
        context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        true
    } catch (_: Exception) { false }

    private fun component(pkg: String, cls: String): Intent =
        Intent().setComponent(ComponentName(pkg, cls))
}

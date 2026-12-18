package com.oksigenia.oksigenia_sos

import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.WindowManager
import android.view.accessibility.AccessibilityManager
import java.io.File
import java.util.zip.ZipEntry
import java.util.zip.ZipOutputStream
import androidx.annotation.NonNull
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    // Solo mantenemos el canal para despertar la pantalla, el SMS va por plugin
    private val CHANNEL = "com.oksigenia.sos/sms"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Los canales reales ('my_foreground', 'oksigenia_alarm') los crea el
        // lado Dart. El canal 'oksigenia_sos_modular_v1' que se creaba aquí
        // quedó huérfano: nada publicaba en él, pero aparecía en los ajustes
        // del sistema y silenciarlo daba falsa sensación de control sobre el
        // servicio. Se borra para retirarlo de instalaciones existentes.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager: NotificationManager =
                getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.deleteNotificationChannel("oksigenia_sos_modular_v1")
        }
    }

    // Arm the watchdog whenever the app comes and goes: monitoring is switched
    // on inside the app, and the chain stops by itself when nothing is armed.
    override fun onResume() {
        super.onResume()
        OksigeniaWatchdog.schedule(this)
    }

    override fun onPause() {
        super.onPause()
        OksigeniaWatchdog.schedule(this)
    }

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                // "sendSMS" ELIMINADO: Lo maneja background_sms
                "bringToFront" -> {
                    wakeUpScreen()
                    val intent = Intent(this, MainActivity::class.java)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                    startActivity(intent)
                    result.success("OK")
                }
                "wakeScreen" -> {
                    wakeUpScreen()
                    result.success("OK")
                }
                // TalkBack and the like explore by touch. Flutter's own flag also
                // turns on for any service that reads the screen (remote desktop,
                // autofill), and the way out after "I'm OK" would then never close.
                "touchExplorationEnabled" -> {
                    val am = getSystemService(Context.ACCESSIBILITY_SERVICE) as AccessibilityManager
                    result.success(am.isEnabled && am.isTouchExplorationEnabled)
                }
                "sleepScreen" -> {
                    allowScreenSleep()
                    result.success("OK")
                }
                "canUseFullScreenIntent" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                        result.success(nm.canUseFullScreenIntent())
                    } else {
                        result.success(true)
                    }
                }
                "requestFullScreenIntentPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT,
                            Uri.parse("package:$packageName")
                        )
                        startActivity(intent)
                    }
                    result.success("OK")
                }
                "getSimCountryIso" -> {
                    val country = try {
                        resources.configuration.locales[0].country.uppercase().trim()
                    } catch (_: Exception) { "" }
                    result.success(country)
                }
                "isSmsPermissionGranted" -> {
                    val granted = checkSelfPermission(android.Manifest.permission.SEND_SMS) ==
                        android.content.pm.PackageManager.PERMISSION_GRANTED
                    result.success(granted)
                }
                // "Share log": sentinel.log (and the rotated sentinel.log.1) to
                // whatever app the person picks. The lines are already scrubbed
                // when written (numbers masked, positions to 3 decimals). With
                // record-mode recordings (shadow/*.csv, sensor samples only)
                // everything goes in one zip. false: there is no log yet.
                "shareLog" -> {
                    val dir = getExternalFilesDir(null) ?: filesDir
                    // The log goes out only as the copies the app has just
                    // scrubbed again (writeScrubbedLogCopies): lines from before
                    // v4.3.4 still carry numbers and exact positions.
                    val shareDir = File(cacheDir, "share")
                    val logs = listOf(File(shareDir, "sentinel.log.1"), File(shareDir, "sentinel.log"))
                        .filter { it.isFile && it.length() > 0 }
                    val recordings = (File(dir, "shadow").listFiles() ?: emptyArray())
                        .filter { it.isFile && it.name.endsWith(".csv") }
                        .sortedBy { it.name }
                    if (logs.isEmpty() && recordings.isEmpty()) {
                        result.success(false)
                    } else {
                        val title = call.argument<String>("title")
                        // Zipping up to ~25 MB of recordings would stall the UI
                        // thread: it runs apart, and the answer comes back on it.
                        Thread {
                            try {
                                val files = if (recordings.isEmpty()) logs else {
                                    shareDir.mkdirs()
                                    val zip = File(shareDir, "oksigenia-sos-log.zip")
                                    ZipOutputStream(zip.outputStream().buffered()).use { out ->
                                        for (f in logs) {
                                            out.putNextEntry(ZipEntry(f.name))
                                            f.inputStream().use { it.copyTo(out) }
                                            out.closeEntry()
                                        }
                                        for (f in recordings) {
                                            out.putNextEntry(ZipEntry("shadow/" + f.name))
                                            f.inputStream().use { it.copyTo(out) }
                                            out.closeEntry()
                                        }
                                    }
                                    listOf(zip)
                                }
                                val uris = ArrayList(files.map {
                                    FileProvider.getUriForFile(this, "$packageName.logs", it)
                                })
                                val send = if (uris.size == 1) {
                                    Intent(Intent.ACTION_SEND).putExtra(Intent.EXTRA_STREAM, uris[0])
                                } else {
                                    Intent(Intent.ACTION_SEND_MULTIPLE)
                                        .putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
                                }
                                send.type = if (files.first().name.endsWith(".zip")) "application/zip" else "text/plain"
                                send.putExtra(Intent.EXTRA_SUBJECT, "Oksigenia SOS: sentinel.log")
                                send.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                runOnUiThread {
                                    startActivity(Intent.createChooser(send, title))
                                    result.success(true)
                                }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("SHARE_FAILED", e.message, null) }
                            }
                        }.start()
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun wakeUpScreen() {
        runOnUiThread {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                setShowWhenLocked(true)
                setTurnScreenOn(true)
            }
            window.addFlags(
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
    }

    private fun allowScreenSleep() {
        runOnUiThread {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
                setShowWhenLocked(false)
                setTurnScreenOn(false)
            }
            window.clearFlags(
                WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON or
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
    }
}
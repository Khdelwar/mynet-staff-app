package net.mynet.mynet_staff

import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: the system fingerprint / screen-lock prompt needs it.
class MainActivity : FlutterFragmentActivity() {
    // The ERP names these two in its urgent pushes (SendStaffPush::URGENT).
    private val offerChannel = "job_offer"
    private val workChannel = "urgent_work"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createChannels()
    }

    // A push that arrives while the app is open draws no notification, so the
    // app asks for the sound itself.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "mynet_staff/alert")
            .setMethodCallHandler { call, result ->
                if (call.method == "play") {
                    try {
                        val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                        RingtoneManager.getRingtone(applicationContext, uri)?.play()
                    } catch (_: Exception) {
                        // No sound set on this phone.
                    }
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun createChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        manager.createNotificationChannel(
            channel(
                offerChannel,
                "কাজের অফার / Job offers",
                RingtoneManager.TYPE_RINGTONE,
                AudioAttributes.USAGE_NOTIFICATION_RINGTONE,
                longArrayOf(0, 600, 300, 600, 300, 600),
            ),
        )
        manager.createNotificationChannel(
            channel(
                workChannel,
                "টিকেট ও ফান্ড / Tickets and fund",
                RingtoneManager.TYPE_NOTIFICATION,
                AudioAttributes.USAGE_NOTIFICATION,
                longArrayOf(0, 400, 200, 400),
            ),
        )
    }

    private fun channel(
        id: String,
        name: String,
        tone: Int,
        usage: Int,
        buzz: LongArray,
    ): NotificationChannel =
        NotificationChannel(id, name, NotificationManager.IMPORTANCE_HIGH).apply {
            setSound(
                RingtoneManager.getDefaultUri(tone),
                AudioAttributes.Builder()
                    .setUsage(usage)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            enableVibration(true)
            vibrationPattern = buzz
            lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
        }
}

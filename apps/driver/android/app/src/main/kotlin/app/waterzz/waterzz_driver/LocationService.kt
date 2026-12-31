package app.waterzz.waterzz_driver

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.IBinder
import android.util.Log
import androidx.core.app.NotificationCompat
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

/**
 * Foreground service that keeps sending the driver's position to Supabase
 * while the app is in the background. Android requires a visible notification.
 */
class LocationService : Service() {

    private var locationManager: LocationManager? = null
    private var tankerId: String? = null
    private var supabaseUrl: String? = null
    private var anonKey: String? = null
    private var accessToken: String? = null

    private val listener = object : LocationListener {
        override fun onLocationChanged(location: Location) {
            pushLocation(location)
        }
        @Deprecated("Deprecated in Java")
        override fun onStatusChanged(provider: String?, status: Int, extras: android.os.Bundle?) {}
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopTracking()
            return START_NOT_STICKY
        }
        tankerId = intent?.getStringExtra(EXTRA_TANKER_ID)
        supabaseUrl = intent?.getStringExtra(EXTRA_URL)
        anonKey = intent?.getStringExtra(EXTRA_ANON_KEY)
        accessToken = intent?.getStringExtra(EXTRA_TOKEN)

        startForegroundCompat()
        startUpdates()
        return START_STICKY
    }

    private fun startForegroundCompat() {
        val channelId = "tracking"
        val nm = getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(NotificationChannel(channelId, "Live location", NotificationManager.IMPORTANCE_LOW))
        }
        val notification: Notification = NotificationCompat.Builder(this, channelId)
            .setContentTitle("Waterzz is sharing your location")
            .setContentText("Customers can see where you are while you are online.")
            .setSmallIcon(android.R.drawable.ic_menu_mylocation)
            .setOngoing(true)
            .build()
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(NOTIFICATION_ID, notification, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun startUpdates() {
        val lm = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        locationManager = lm
        try {
            lm.requestLocationUpdates(LocationManager.GPS_PROVIDER, 15_000L, 10f, listener)
        } catch (e: SecurityException) {
            Log.e(TAG, "Location permission missing", e)
            stopSelf()
        }
    }

    private fun stopTracking() {
        locationManager?.removeUpdates(listener)
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    /** Sends one location row to Supabase via its REST API (PATCH tankers). */
    private fun pushLocation(location: Location) {
        val id = tankerId ?: return
        val url = supabaseUrl ?: return
        val key = anonKey ?: return
        val token = accessToken ?: return
        Thread {
            try {
                val body = JSONObject()
                    .put("current_lat", location.latitude)
                    .put("current_lng", location.longitude)
                    .put("location_updated_at", java.time.Instant.now().toString())
                val conn = URL("$url/rest/v1/tankers?id=eq.$id").openConnection() as HttpURLConnection
                conn.requestMethod = "PATCH"
                conn.setRequestProperty("apikey", key)
                conn.setRequestProperty("Authorization", "Bearer $token")
                conn.setRequestProperty("Content-Type", "application/json")
                conn.setRequestProperty("Prefer", "return=minimal")
                conn.doOutput = true
                conn.outputStream.use { it.write(body.toString().toByteArray()) }
                val code = conn.responseCode
                if (code >= 300) Log.w(TAG, "Location update failed: HTTP $code")
                conn.disconnect()
            } catch (e: Exception) {
                Log.w(TAG, "Location update error", e)
            }
        }.start()
    }

    override fun onDestroy() {
        locationManager?.removeUpdates(listener)
        super.onDestroy()
    }

    companion object {
        private const val TAG = "LocationService"
        private const val NOTIFICATION_ID = 1001
        const val ACTION_STOP = "app.waterzz.STOP_TRACKING"
        const val EXTRA_TANKER_ID = "tanker_id"
        const val EXTRA_URL = "supabase_url"
        const val EXTRA_ANON_KEY = "anon_key"
        const val EXTRA_TOKEN = "access_token"
    }
}

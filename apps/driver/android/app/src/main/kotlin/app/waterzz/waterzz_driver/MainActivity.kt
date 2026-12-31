package app.waterzz.waterzz_driver

import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "start" -> {
                    val intent = Intent(this, LocationService::class.java).apply {
                        putExtra(LocationService.EXTRA_TANKER_ID, call.argument<String>("tankerId"))
                        putExtra(LocationService.EXTRA_URL, call.argument<String>("supabaseUrl"))
                        putExtra(LocationService.EXTRA_ANON_KEY, call.argument<String>("anonKey"))
                        putExtra(LocationService.EXTRA_TOKEN, call.argument<String>("accessToken"))
                    }
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(intent) else startService(intent)
                    result.success(true)
                }
                "stop" -> {
                    val intent = Intent(this, LocationService::class.java).setAction(LocationService.ACTION_STOP)
                    startService(intent)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    companion object {
        const val CHANNEL = "app.waterzz/location"
    }
}

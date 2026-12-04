package com.example.pediacare

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

open class MainActivity : FlutterActivity() {
    private val channelName = "com.example.pediacare/app_icon"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "setIcon") {
                    val tier = call.argument<String>("tier") ?: "basic"
                    switchLauncherIcon(tier)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun switchLauncherIcon(tier: String) {
        val pm = applicationContext.packageManager
        val pkg = applicationContext.packageName
        val targets = mapOf(
            "basic" to "$pkg.MainActivity",
            "plus" to "$pkg.PlusLauncherActivity",
            "pro" to "$pkg.ProLauncherActivity"
        )
        val activeClass = targets[tier] ?: targets["basic"]!!
        for ((_, className) in targets) {
            val state = if (className == activeClass) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            }
            pm.setComponentEnabledSetting(
                ComponentName(pkg, className),
                state,
                PackageManager.DONT_KILL_APP
            )
        }
    }
}

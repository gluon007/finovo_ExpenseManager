package com.example.finovo_v_1

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.finovo.app_icon"
        private val ICON_ALIASES = mapOf(
            "dark" to ".MainActivityDark",
            "light" to ".MainActivityLight",
            "dark_mono" to ".MainActivityDarkMono",
            "light_mono" to ".MainActivityLightMono",
        )
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppIcon" -> result.success(currentIconKey())
                    "setAppIcon" -> {
                        val key = call.argument<String>("icon")
                        if (key == null || !ICON_ALIASES.containsKey(key)) {
                            result.error("INVALID_ICON", "Unknown icon key: $key", null)
                        } else {
                            switchIcon(key)
                            result.success(true)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun currentIconKey(): String {
        val pm = packageManager
        for ((key, alias) in ICON_ALIASES) {
            val component = ComponentName(packageName, "$packageName$alias")
            val state = pm.getComponentEnabledSetting(component)
            if (state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED) {
                return key
            }
        }
        return "dark"
    }

    private fun switchIcon(targetKey: String) {
        val pm = packageManager
        val targetAlias = ICON_ALIASES[targetKey] ?: return

        // Enable target alias first so there is always an active launcher entry.
        val enableComponent = ComponentName(packageName, "$packageName$targetAlias")
        pm.setComponentEnabledSetting(
            enableComponent,
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )

        for ((key, alias) in ICON_ALIASES) {
            if (key == targetKey) continue
            val component = ComponentName(packageName, "$packageName$alias")
            pm.setComponentEnabledSetting(
                component,
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
    }
}

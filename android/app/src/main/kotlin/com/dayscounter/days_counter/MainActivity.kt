package com.dayscounter.days_counter

import android.content.ComponentName
import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.dayscounter.days_counter/icon"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "setIcon" -> {
                    val iconName = call.argument<String>("iconName")
                    setAppIcon(iconName)
                    result.success(null)
                }
                "getCurrentIcon" -> {
                    result.success(getCurrentIcon())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun setAppIcon(iconName: String?) {
        val packageManager = packageManager
        val packageName = packageName

        // List of all activity aliases
        val aliases = listOf(
            "$packageName.MainActivity",
            "$packageName.MainActivityRepublic",
            "$packageName.MainActivityIndependence"
        )

        // Determine which component to enable
        val targetComponent = when (iconName) {
            "republic" -> "$packageName.MainActivityRepublic"
            "independence" -> "$packageName.MainActivityIndependence"
            else -> "$packageName.MainActivity"
        }

        // Disable all aliases except the target
        aliases.forEach { alias ->
            val component = ComponentName(packageName, alias)
            val newState = if (alias == targetComponent) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            }
            
            try {
                packageManager.setComponentEnabledSetting(
                    component,
                    newState,
                    PackageManager.DONT_KILL_APP
                )
            } catch (e: Exception) {
                // Component might not exist, ignore
            }
        }
    }

    private fun getCurrentIcon(): String {
        val packageManager = packageManager
        val packageName = packageName

        val aliases = mapOf(
            "$packageName.MainActivityRepublic" to "republic",
            "$packageName.MainActivityIndependence" to "independence",
            "$packageName.MainActivity" to "default"
        )

        for ((component, name) in aliases) {
            try {
                val state = packageManager.getComponentEnabledSetting(
                    ComponentName(packageName, component)
                )
                if (state == PackageManager.COMPONENT_ENABLED_STATE_ENABLED ||
                    (state == PackageManager.COMPONENT_ENABLED_STATE_DEFAULT && component.endsWith(".MainActivity"))) {
                    return name
                }
            } catch (e: Exception) {
                // Ignore
            }
        }

        return "default"
    }
}

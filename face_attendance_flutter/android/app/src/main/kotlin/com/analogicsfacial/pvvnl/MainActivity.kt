package com.analogicsfacial.pvvnl

import android.content.Context
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity(){
    private val CHANNEL = "com.analogicsfacial.pvvnl/developer_settings"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAutoTimeEnabled" -> result.success(isAutoTimeEnabled())
                "isDeveloperOptionsEnabled" -> result.success(isDeveloperOptionsEnabled())
                "isUsbDebuggingEnabled" -> result.success(isUsbDebuggingEnabled())
                else -> result.notImplemented()
            }
        }
    }

    private fun isDeveloperOptionsEnabled(): Boolean {
        return Settings.Global.getInt(contentResolver, Settings.Global.DEVELOPMENT_SETTINGS_ENABLED, 0) == 1
    }

    private fun isUsbDebuggingEnabled(): Boolean {
        return Settings.Global.getInt(contentResolver, Settings.Global.ADB_ENABLED, 0) == 1
    }

    private fun isAutoTimeEnabled(): Boolean {
        return try {
            Settings.Global.getInt(contentResolver, Settings.Global.AUTO_TIME) == 1
        } catch (e: Settings.SettingNotFoundException) {
            false
        }
    }
}

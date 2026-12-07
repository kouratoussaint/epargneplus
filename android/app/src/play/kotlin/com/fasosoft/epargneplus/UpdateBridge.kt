package com.fasosoft.epargneplus

import android.app.Activity
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Variante Google Play : aucune mise à jour intégrée (le Store s'en charge). */
object UpdateBridge {
    fun register(messenger: BinaryMessenger, activity: Activity) {
        MethodChannel(messenger, "com.fasosoft.epargneplus/update").setMethodCallHandler { call, result ->
            if (call.method == "info") result.success(mapOf("supported" to false)) else result.notImplemented()
        }
    }
}

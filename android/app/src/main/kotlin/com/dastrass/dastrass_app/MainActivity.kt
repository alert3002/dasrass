package com.dastrass.dastrass_app

import android.content.Context
import android.content.SharedPreferences
import android.graphics.Color
import android.os.Build
import android.os.Bundle
import android.view.View
import android.view.WindowManager
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsControllerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
  override fun provideFlutterEngine(context: Context): FlutterEngine? {
    return FlutterEngineCache.getInstance().get(DastrassApplication.ENGINE_ID)
  }

  override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    applySystemBarsForPref(readThemePref())
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, THEME_CHANNEL)
      .setMethodCallHandler { call, result ->
        if (call.method == "setThemePref") {
          val value = call.arguments as? String ?: "system"
          nativeThemePrefs(this).edit().putString(THEME_KEY, value).apply()
          applySystemBarsForPref(value)
          result.success(null)
        } else {
          result.notImplemented()
        }
      }
  }

  private fun readThemePref(): String =
    nativeThemePrefs(this).getString(THEME_KEY, "system") ?: "system"

  private fun applySystemBarsForPref(pref: String) {
    val dark = when (pref) {
      "dark" -> true
      "light" -> false
      "auto" -> {
        // Мисли ThemeController.resolveAutoPhase (UTC+5): 08–19 light.
        val hour = java.util.Calendar.getInstance(
          java.util.TimeZone.getTimeZone("Asia/Dushanbe"),
        ).get(java.util.Calendar.HOUR_OF_DAY)
        hour < 8 || hour >= 19
      }
      else -> {
        val night =
          (resources.configuration.uiMode and android.content.res.Configuration.UI_MODE_NIGHT_MASK) ==
            android.content.res.Configuration.UI_MODE_NIGHT_YES
        night
      }
    }
    window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
    // Transparent — рангро Flutter (футер / scaffold) кашид; бе рахи дукарата.
    window.statusBarColor = Color.TRANSPARENT
    window.navigationBarColor = Color.TRANSPARENT
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      window.isNavigationBarContrastEnforced = false
    }
    WindowCompat.setDecorFitsSystemWindows(window, false)
    val controller = WindowInsetsControllerCompat(window, window.decorView)
    controller.isAppearanceLightStatusBars = !dark
    controller.isAppearanceLightNavigationBars = !dark
    @Suppress("DEPRECATION")
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
      var flags = window.decorView.systemUiVisibility
      flags = if (!dark) {
        flags or View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR
      } else {
        flags and View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR.inv()
      }
      window.decorView.systemUiVisibility = flags
    }
  }

  private fun nativeThemePrefs(context: Context): SharedPreferences =
    context.getSharedPreferences(NATIVE_PREFS, Context.MODE_PRIVATE)

  companion object {
    private const val THEME_CHANNEL = "com.dastrass/theme"
    private const val NATIVE_PREFS = "dastrass_native_prefs"
    private const val THEME_KEY = "theme"
  }
}

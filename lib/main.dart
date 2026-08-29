import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yandex_mobileads/mobile_ads.dart';

import 'app_bootstrap.dart';
import 'services/app_tracking.dart';
import 'services/yandex_ads_config.dart';
import 'theme/app_theme.dart';
import 'theme/system_ui_style.dart';
import 'theme/theme_controller.dart';

Future<void> _loadFontsInBackground() async {
  await GoogleFonts.pendingFonts([GoogleFonts.notoSans()]);
  enableGoogleFonts();
  ThemeController.instance.refreshAfterFontsLoaded();
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Edge-to-edge: як inset (SafeArea / футер), бе отступи дукарата дар баъзе телефонҳо.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  // Пеш аз UI — статус/навбар бо ранги приложение.
  final platformDark =
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
  SystemChrome.setSystemUIOverlayStyle(
    dastrassSystemUiOverlayStyle(isDark: platformDark),
  );
  unawaited(_loadFontsInBackground());
  if (YandexAdsConfig.isSupported) {
    // Диалог ATT показывается только активному приложению, поэтому реклама
    // инициализируется после первого кадра, а не до runApp.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_initAds());
    });
  }
  runApp(const DastrassBootstrap());
}

Future<void> _initAds() async {
  await AppTracking.requestIfNeeded();
  await YandexAds.initialize();
}

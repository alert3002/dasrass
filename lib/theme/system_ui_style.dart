import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'theme_controller.dart';

/// Статус-бар + навбар система (3 кнопка) — ранги сафед/сиёҳи приложение.
/// Навбар — transparent (edge-to-edge): ранги футер худ дар safe-area кашида мешавад,
/// вагарна дар баъзе телефонҳо рахи сафед зери таббар пайдо мешавад.
SystemUiOverlayStyle dastrassSystemUiOverlayStyle({
  required bool isDark,
}) {
  if (isDark) {
    return const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarContrastEnforced: false,
    );
  }
  return const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
  );
}

bool resolveAppIsDark(BuildContext context) {
  final mode = ThemeController.instance.mode;
  switch (mode) {
    case ThemeMode.dark:
      return true;
    case ThemeMode.light:
      return false;
    case ThemeMode.system:
      return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }
}

void applyDastrassSystemUi(BuildContext context) {
  final dark = resolveAppIsDark(context);
  SystemChrome.setSystemUIOverlayStyle(
    dastrassSystemUiOverlayStyle(isDark: dark),
  );
}

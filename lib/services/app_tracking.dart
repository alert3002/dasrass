import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';

/// Запрос App Tracking Transparency (только iOS).
///
/// Apple требует показать это окно до использования IDFA. Пока разрешение не
/// запрошено, рекламная сеть получает нулевой IDFA и показывает контекстную
/// рекламу — приложение работает, но доход ниже.
class AppTracking {
  AppTracking._();

  static Future<void>? _pending;

  /// Разрешил ли пользователь отслеживание. На Android — всегда true:
  /// там идентификатор доступен без отдельного запроса.
  static bool get isAuthorized => _status == TrackingStatus.authorized;
  static TrackingStatus _status = TrackingStatus.notSupported;

  /// Спрашивает один раз за установку. Диалог показывается только когда
  /// приложение уже активно, поэтому вызывать после первого кадра.
  /// Повторные вызовы ждут тот же запрос — реклама не грузится раньше ответа.
  static Future<void> requestIfNeeded() => _pending ??= _request();

  static Future<void> _request() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;

    try {
      _status = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (_status != TrackingStatus.notDetermined) return;
      // Системному диалогу нужно, чтобы окно приложения успело стать активным.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      _status = await AppTrackingTransparency.requestTrackingAuthorization();
    } catch (_) {
      // Отсутствие разрешения не должно ломать запуск приложения.
    }
  }
}

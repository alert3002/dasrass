import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../router/app_router.dart';
import '../utils/network_error_message.dart';
import '../utils/reels_feed_cache.dart';
import 'dastrass_api.dart';
import 'listing_refresh_hub.dart';

/// Глобальная публикация объявления: не отменяется при смене вкладки / dispose экрана.
class AdPublishService extends ChangeNotifier {
  AdPublishService._();
  static final AdPublishService instance = AdPublishService._();

  bool _publishing = false;
  double _progress = 0;
  String? _errorMessage;
  String? _lastAdId;

  bool get isPublishing => _publishing;
  double get progress => _progress;
  String? get errorMessage => _errorMessage;
  String? get lastAdId => _lastAdId;

  /// 0..100; send capped at 95 until server responds.
  int get progressPercent => (_progress * 100).clamp(0, 100).round();

  Future<bool> publish({
    required Map<String, String> fields,
    required List<({Uint8List bytes, String filename})> photos,
    ({Uint8List bytes, String filename})? video,
  }) async {
    if (_publishing) return false;

    _publishing = true;
    _progress = 0.02;
    _errorMessage = null;
    _lastAdId = null;
    notifyListeners();

    try {
      final res = await DastrassApi.instance.createAd(
        fields: fields,
        photos: photos,
        video: video,
        onSendProgress: (sent, total) {
          if (total <= 0) return;
          // Байты ушли ≠ объявление сохранено — не показываем 100% до ответа.
          final fraction = (sent / total).clamp(0.0, 1.0);
          _progress = (fraction * 0.95).clamp(0.02, 0.95);
          notifyListeners();
        },
      );

      final id = '${res['id'] ?? ''}'.trim();
      if (id.isEmpty) {
        throw ApiException('Нет id в ответе');
      }

      _progress = 1;
      _lastAdId = id;
      notifyListeners();

      // Кэши кӯҳнаи категория/рӯйхатро тоза — эълони нав фавран пайдо шавад.
      await DastrassApi.instance.invalidateListingCaches();
      if (video != null) {
        unawaited(ReelsFeedCache.instance.refresh(force: true));
      }
      ListingRefreshHub.instance.bump(adId: id);

      _showSnack('Ваше объявление будет добавлено.');
      final ctx = rootNavigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        GoRouter.of(ctx).go('/profile');
      }
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      _showSnack(e.message, isError: true);
      if (e.code == 'INSUFFICIENT_BALANCE') {
        final ctx = rootNavigatorKey.currentContext;
        if (ctx != null && ctx.mounted) {
          GoRouter.of(ctx).go('/profile');
        }
      }
      return false;
    } catch (e) {
      final msg = friendlyErrorMessage(e);
      _errorMessage = msg;
      notifyListeners();
      _showSnack(msg, isError: true);
      return false;
    } finally {
      _publishing = false;
      _progress = 0;
      notifyListeners();
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) return;
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red.shade700 : null,
      ),
    );
  }
}

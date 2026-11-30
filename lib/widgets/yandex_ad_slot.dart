import 'dart:async';

import 'package:flutter/material.dart';
import 'package:yandex_mobileads/mobile_ads.dart';

import '../services/app_tracking.dart';
import '../services/yandex_ads_config.dart';
import '../theme/app_theme.dart';

/// Рекламный блок РСЯ, оформленный под наши баннер и карточку объявления.
///
/// Пока идёт загрузка, платформенное view обязано остаться в дереве — иначе
/// нативный SDK её не начнёт. Поэтому блок не исчезает сам: при заданной
/// [height] сверху лежит [placeholder], а без неё блок сжимается до 1 пикселя.
/// Когда рекламы нет, вызывается [onFailed] — родитель убирает блок целиком.
class YandexAdSlot extends StatefulWidget {
  const YandexAdSlot({
    super.key,
    this.unitId,
    this.height,
    this.placeholder,
    this.borderRadius = 12,
    this.margin = EdgeInsets.zero,
    this.decorate = true,
    this.inlineMaxHeight,
    this.fitCreativeHeight = false,
    this.fillSlot = false,
    this.onFailed,
    this.onLoaded,
  });

  /// ID блока РСЯ. По умолчанию — плитка в списке объявлений.
  final String? unitId;

  /// Точная / макс. высота блока: ячейка сетки или страница слайдера.
  /// Без неё блок сам подстраивается под высоту креатива.
  final double? height;

  /// Заглушка на время загрузки. Нужна только вместе с [height].
  final Widget? placeholder;

  /// Радиус баннера на главной (16) или карточки объявления (12).
  final double borderRadius;

  /// Отступы применяются только когда реклама показана.
  final EdgeInsets margin;

  /// Подложка и скругление. В слайдере не нужны — там своя рамка.
  final bool decorate;

  /// Макс. высота inline-баннера (главная). Без [height] — для BannerAdSize.inline.
  final double? inlineMaxHeight;

  /// Пас аз load ба баландии креатив фишурда шавад (ҷои холии сафед нест).
  final bool fitCreativeHeight;

  /// Слот андозаи додашударо нигоҳ медорад (слайдер / 2 карточка)
  /// ва креативро дар марказ ҷой медиҳад — ба борикӣ фишурда намешавад.
  final bool fillSlot;

  final VoidCallback? onFailed;
  final VoidCallback? onLoaded;

  @override
  State<YandexAdSlot> createState() => _YandexAdSlotState();
}

class _YandexAdSlotState extends State<YandexAdSlot> {
  BannerAd? _banner;
  StreamSubscription<BannerAdLoadState>? _stateSub;
  Timer? _timeout;
  bool _loaded = false;
  bool _failed = false;
  bool _starting = false;
  int _loadAttempt = 0;
  int? _requestedWidth;
  double? _creativeHeight;

  /// Макс. баландии дархост — то баландии слот (слайдер / қатори 2 карточка).
  static int _yandexMaxHeight(BuildContext context, double requested) {
    final screenH = MediaQuery.sizeOf(context).height;
    final cap = (screenH * 0.42).floor().clamp(120, 420);
    return requested.round().clamp(50, cap);
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _stateSub?.cancel();
    _banner?.destroy();
    super.dispose();
  }

  void _markFailed() {
    if (_failed) return;
    _timeout?.cancel();
    _starting = false;
    setState(() => _failed = true);
    widget.onFailed?.call();
  }

  void _destroyBanner() {
    _timeout?.cancel();
    _stateSub?.cancel();
    _stateSub = null;
    _banner?.destroy();
    _banner = null;
  }

  Future<void> _createAndLoad(int width, double maxHeightPx) async {
    if (_failed || _starting || _loaded) return;
    final unitId = widget.unitId ?? YandexAdsConfig.listUnitId;
    if (unitId.isEmpty) {
      _markFailed();
      return;
    }

    _starting = true;
    _requestedWidth = width;
    final maxHeight = _yandexMaxHeight(context, maxHeightPx);
    // ignore: avoid_print
    print('YandexAds: load unit=$unitId ${width}x$maxHeight try=$_loadAttempt');

    _destroyBanner();
    final banner = BannerAd(
      adSize: BannerAdSize.inline(
        width: width,
        maxHeight: maxHeight,
      ),
    );

    _stateSub = banner.loadStateStream.listen((state) {
      if (!mounted || _failed) return;
      if (state is BannerAdLoadStateLoaded) {
        _timeout?.cancel();
        _starting = false;
        setState(() {
          _loaded = true;
          _creativeHeight = state.height.toDouble();
        });
        widget.onLoaded?.call();
      } else if (state is BannerAdLoadStateError) {
        // ignore: avoid_print
        print('YandexAds: error unit=$unitId ${state.error}');
        unawaited(_onLoadError(unitId, width, maxHeightPx));
      }
    });

    _banner = banner;
    _timeout?.cancel();
    _timeout = Timer(const Duration(seconds: 12), () {
      if (!mounted || _loaded || _failed) return;
      // ignore: avoid_print
      print('YandexAds: timeout unit=$unitId');
      unawaited(_onLoadError(unitId, width, maxHeightPx));
    });

    try {
      await AppTracking.requestIfNeeded();
      if (!mounted || _failed) return;
      await banner.load(AdRequest(adUnitId: unitId));
    } catch (e) {
      // ignore: avoid_print
      print('YandexAds: exception unit=$unitId $e');
      await _onLoadError(unitId, width, maxHeightPx);
      return;
    }
    if (mounted) setState(() {});
  }

  Future<void> _onLoadError(
    String unitId,
    int width,
    double maxHeightPx,
  ) async {
    if (!mounted || _failed || _loaded) return;
    if (_loadAttempt < 1) {
      _loadAttempt++;
      _starting = false;
      _destroyBanner();
      if (mounted) setState(() {});
      await Future<void>.delayed(const Duration(seconds: 2));
      if (!mounted || _failed || _loaded) return;
      await _createAndLoad(width, maxHeightPx);
      return;
    }
    _destroyBanner();
    _markFailed();
  }

  Widget _wrapAd(Widget ad, {required bool clip}) {
    if (!clip) return ad;
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: ad,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!YandexAdsConfig.isSupported || _failed) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.floor()
            : MediaQuery.sizeOf(context).width.floor();
        if (width <= 0) return const SizedBox.shrink();

        final maxHeightPx = widget.height ??
            widget.inlineMaxHeight ??
            (constraints.maxHeight.isFinite && constraints.maxHeight > 0
                ? constraints.maxHeight
                : MediaQuery.sizeOf(context).height * 0.35);

        if (_banner == null && !_starting && !_loaded && !_failed) {
          scheduleMicrotask(() {
            if (mounted &&
                _banner == null &&
                !_starting &&
                !_loaded &&
                !_failed) {
              _createAndLoad(width, maxHeightPx);
            }
          });
        } else if (_loaded &&
            _requestedWidth != null &&
            (width - _requestedWidth!).abs() > 24) {
          scheduleMicrotask(() {
            if (!mounted || _failed) return;
            _loaded = false;
            _loadAttempt = 0;
            _starting = false;
            _destroyBanner();
            setState(() => _creativeHeight = null);
          });
        }

        final banner = _banner;
        final dark = Theme.of(context).brightness == Brightness.dark;
        final surface = dark ? AppColors.cardDark : Colors.white;

        Widget? ad;
        if (banner != null) {
          ad = AdWidget(bannerAd: banner);
          if (widget.decorate) {
            ad = _wrapAd(ad, clip: true);
          }
        }

        if (widget.height != null) {
          final maxH = widget.height!;
          final keepSlot = widget.fillSlot || !widget.fitCreativeHeight;
          final boxH = !keepSlot &&
                  _loaded &&
                  _creativeHeight != null &&
                  _creativeHeight! > 0
              ? _creativeHeight!.clamp(50.0, maxH)
              : maxH;

          Widget? placedAd = ad;
          if (placedAd != null && widget.fillSlot && _loaded) {
            // Креативро дар слоти калон марказ мекунем (слайдер / 2 карточка).
            placedAd = Center(
              child: SizedBox(
                width: double.infinity,
                height: (_creativeHeight ?? boxH).clamp(50.0, boxH),
                child: placedAd,
              ),
            );
          }

          return SizedBox(
            height: boxH,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              alignment: Alignment.center,
              children: [
                if (widget.decorate)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius:
                          BorderRadius.circular(widget.borderRadius),
                    ),
                  ),
                if (placedAd != null)
                  Positioned.fill(
                    child: widget.decorate
                        ? _wrapAd(placedAd, clip: true)
                        : placedAd,
                  ),
                if (!_loaded && widget.placeholder != null)
                  widget.placeholder!,
              ],
            ),
          );
        }

        if (ad == null) return const SizedBox.shrink();

        if (!_loaded) {
          return ClipRect(
            child: SizedBox(
              height: 1,
              width: double.infinity,
              child: OverflowBox(
                alignment: Alignment.topCenter,
                minHeight: 0,
                maxHeight: double.infinity,
                child: ad,
              ),
            ),
          );
        }

        final displayHeight = _creativeHeight ?? 0;

        Widget sizedAd;
        if (displayHeight > 0) {
          sizedAd = SizedBox(
            width: double.infinity,
            height: displayHeight,
            child: ad,
          );
        } else {
          sizedAd = ad;
        }

        return Padding(
          padding: widget.margin,
          child: widget.decorate
              ? Material(
                  color: surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(widget.borderRadius),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: sizedAd,
                )
              : sizedAd,
        );
      },
    );
  }
}

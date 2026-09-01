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
    this.onFailed,
    this.onLoaded,
  });

  /// ID блока РСЯ. По умолчанию — плитка в списке объявлений.
  final String? unitId;

  /// Точная высота блока: ячейка сетки или страница слайдера.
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

  final VoidCallback? onFailed;
  final VoidCallback? onLoaded;

  @override
  State<YandexAdSlot> createState() => _YandexAdSlotState();
}

class _YandexAdSlotState extends State<YandexAdSlot> {
  BannerAd? _banner;
  StreamSubscription<BannerAdLoadState>? _stateSub;
  bool _loaded = false;
  bool _failed = false;
  int? _requestedWidth;
  double? _creativeHeight;

  @override
  void dispose() {
    _stateSub?.cancel();
    _banner?.destroy();
    super.dispose();
  }

  void _markFailed() {
    if (_failed) return;
    setState(() => _failed = true);
    widget.onFailed?.call();
  }

  Future<void> _createAndLoad(int width, double maxHeightPx) async {
    final unitId = widget.unitId ?? YandexAdsConfig.listUnitId;
    if (unitId.isEmpty) {
      _markFailed();
      return;
    }

    _requestedWidth = width;
    final maxHeight = maxHeightPx.round();
    final banner = BannerAd(
      adSize: BannerAdSize.inline(
        width: width,
        maxHeight: maxHeight < 60 ? 60 : maxHeight,
      ),
    );

    _stateSub = banner.loadStateStream.listen((state) {
      if (!mounted) return;
      if (state is BannerAdLoadStateLoaded) {
        setState(() {
          _loaded = true;
          _creativeHeight = state.height.toDouble();
        });
        widget.onLoaded?.call();
      } else if (state is BannerAdLoadStateError) {
        // Причина отказа видна в logcat/консоли — без неё «рекламы нет»
        // не отличить от неверного unit id или бана площадки.
        debugPrint('YandexAds: ${state.error}');
        _markFailed();
      }
    });

    _banner = banner;
    try {
      // На iOS без ответа на ATT рекламная сеть не получит IDFA.
      await AppTracking.requestIfNeeded();
      if (!mounted) return;
      await banner.load(AdRequest(adUnitId: unitId));
    } catch (e) {
      debugPrint('YandexAds: load failed for $unitId — $e');
      if (mounted) _markFailed();
      return;
    }
    // Платформенное view создаётся внутри load(); без перерисовки AdWidget
    // останется с пустым child и загрузка не стартует.
    if (mounted) setState(() {});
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
                : MediaQuery.sizeOf(context).height * 0.45);

        if (_banner == null) {
          scheduleMicrotask(() {
            if (mounted && _banner == null) _createAndLoad(width, maxHeightPx);
          });
        } else if (_requestedWidth != null && _requestedWidth != width) {
          // Поворот экрана или смена раскладки — прежний размер уже не подходит.
          scheduleMicrotask(() {
            if (!mounted) return;
            _stateSub?.cancel();
            _banner?.destroy();
            setState(() {
              _banner = null;
              _loaded = false;
              _creativeHeight = null;
            });
          });
        }

        final banner = _banner;
        final dark = Theme.of(context).brightness == Brightness.dark;
        final surface = dark ? AppColors.cardDark : Colors.white;

        Widget? ad;
        if (banner != null) {
          ad = AdWidget(bannerAd: banner);
          if (widget.decorate) {
            ad = ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: ad,
            );
          }
        }

        // Точный размер задан родителем: отдаём платформенному view всю клетку,
        // раскладку внутри делает сам SDK. Сверху до загрузки лежит заглушка —
        // визуально это обычная карточка.
        if (widget.height != null) {
          return SizedBox(
            height: widget.height,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (widget.decorate)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(widget.borderRadius),
                    ),
                  ),
                if (ad != null) SizedBox.expand(child: ad),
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

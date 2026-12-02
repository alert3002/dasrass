import 'package:flutter/material.dart';

import 'ad_listing_layout.dart';
import 'dastrass_ad_listing_card.dart';
import 'shimmer_skeleton.dart';
import 'yandex_ad_slot.dart';
import '../services/yandex_ads_config.dart';
import '../utils/ad_format.dart';

/// Параметры сетки объявлений (2 колонки, как «Рекомендация» на главной).
class AdListingGridMetrics {
  const AdListingGridMetrics({
    required this.gap,
    required this.cellWidth,
    required this.mediaHeight,
    required this.bodyHeight,
    required this.tileHeight,
  });

  static const double defaultGap = AdListingCardLayout.gridGap;
  static const double defaultBodyHeight = AdListingCardLayout.bodyHeight;

  final double gap;
  final double cellWidth;
  final double mediaHeight;
  final double bodyHeight;
  final double tileHeight;

  factory AdListingGridMetrics.forWidth(double width, {int columns = 2}) {
    const gap = defaultGap;
    const bodyHeight = defaultBodyHeight;
    final cellW = (width - gap * (columns - 1)) / columns;
    return AdListingGridMetrics(
      gap: gap,
      cellWidth: cellW,
      mediaHeight: cellW,
      bodyHeight: bodyHeight,
      tileHeight: cellW + bodyHeight,
    );
  }

  /// Одна карточка на всю ширину (поиск, автор, телефон).
  factory AdListingGridMetrics.forFullWidth(double width) {
    const gap = defaultGap;
    const bodyHeight = defaultBodyHeight;
    final mediaHeight = (width * 10 / 16).clamp(168.0, 240.0);
    return AdListingGridMetrics(
      gap: gap,
      cellWidth: width,
      mediaHeight: mediaHeight,
      bodyHeight: bodyHeight,
      tileHeight: mediaHeight + bodyHeight,
    );
  }

  /// Баннер пурра = баландии сурати як карточкаи объявление.
  double get fullWidthAdHeight => mediaHeight;
}

class _AdSlotEntry {
  const _AdSlotEntry(this.slot);
  final int slot;
}

/// Вставка рекламы каждые [step] объявлений.
///
/// Для сетки 2×N реклама — полная ширина (место 2 карточек).
/// Если рекламы нет — слот убирается, пустого места не остаётся.
mixin _InlineAdSlots<T extends StatefulWidget> on State<T> {
  final _emptyAdSlots = <int>{};

  /// Блоки: карточка | рекламный слот. [step] == 0 — без рекламы.
  List<Object> withAdSlots(List<Map<String, dynamic>> visible, int step) {
    final out = <Object>[];
    for (var i = 0; i < visible.length; i++) {
      out.add(visible[i]);
      final count = i + 1;
      if (step > 0 && count % step == 0 && !_emptyAdSlots.contains(count)) {
        out.add(_AdSlotEntry(count));
      }
    }
    return out;
  }

  Widget _adTile(int slot, AdListingGridMetrics m, {required bool fullWidth}) {
    // Пурра = баландии сурати карточка; ним = ҳамон сурат.
    final h = fullWidth ? m.fullWidthAdHeight : m.mediaHeight;
    final radius = fullWidth ? 16.0 : 12.0;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: YandexAdSlot(
        key: ValueKey('listing-ad-$slot'),
        unitId: YandexAdsConfig.listUnitId,
        height: h,
        // Баландии креатив — бе ҳошияи тира/сафед атрофи баннер.
        fitCreativeHeight: true,
        fillSlot: false,
        decorate: false,
        borderRadius: radius,
        placeholder: ShimmerBox(height: h, borderRadius: radius),
        onFailed: () {
          if (mounted) setState(() => _emptyAdSlots.add(slot));
        },
      ),
    );
  }

  /// Қаторҳои 2-сутуна + баннерҳои пурра пас аз ҳар [step] эълон.
  List<Widget> buildGridRows({
    required List<Map<String, dynamic>> visible,
    required AdListingGridMetrics m,
    required int step,
    bool favoritesListMode = false,
    VoidCallback? onRemovedFromFavorites,
  }) {
    final rows = <Widget>[];
    var i = 0;
    while (i < visible.length) {
      final left = visible[i];
      final hasRight = i + 1 < visible.length;
      final right = hasRight ? visible[i + 1] : null;
      final from = i + 1;
      final to = hasRight ? i + 2 : i + 1;

      // Фосилаи қабл аз баннер камтар — ҷои холии боло кам мешавад.
      var adAfterThisRow = false;
      for (var count = from; count <= to; count++) {
        if (step > 0 &&
            count % step == 0 &&
            !_emptyAdSlots.contains(count)) {
          adAfterThisRow = true;
          break;
        }
      }

      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: adAfterThisRow ? 4 : m.gap),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _tile(
                  ad: left,
                  metrics: m,
                  favoritesListMode: favoritesListMode,
                  onRemovedFromFavorites: onRemovedFromFavorites,
                ),
              ),
              SizedBox(width: m.gap),
              Expanded(
                child: right != null
                    ? _tile(
                        ad: right,
                        metrics: m,
                        favoritesListMode: favoritesListMode,
                        onRemovedFromFavorites: onRemovedFromFavorites,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );

      for (var count = from; count <= to; count++) {
        if (step > 0 &&
            count % step == 0 &&
            !_emptyAdSlots.contains(count)) {
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: m.gap),
              child: _adTile(count, m, fullWidth: true),
            ),
          );
        }
      }

      i = to;
    }
    return rows;
  }
}

/// Сетка 2×N с фиксированной высотой плитки (главная, категории, похожие).
class AdListingGrid extends StatefulWidget {
  const AdListingGrid({
    super.key,
    required this.ads,
    this.padding = EdgeInsets.zero,
    this.physics,
    this.shrinkWrap = false,
    this.favoritesListMode = false,
    this.onRemovedFromFavorites,
    this.inlineAdInterval = 0,
  });

  final List<Map<String, dynamic>> ads;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool favoritesListMode;
  final VoidCallback? onRemovedFromFavorites;

  /// Через сколько объявлений ставить полный баннер (место 2 карточек). 0 — без.
  final int inlineAdInterval;

  @override
  State<AdListingGrid> createState() => _AdListingGridState();
}

class _AdListingGridState extends State<AdListingGrid> with _InlineAdSlots {
  @override
  Widget build(BuildContext context) {
    final visible = adsWithListingPhotos(widget.ads);
    return LayoutBuilder(
      builder: (context, constraints) {
        final m = AdListingGridMetrics.forWidth(constraints.maxWidth);
        final rows = buildGridRows(
          visible: visible,
          m: m,
          step: widget.inlineAdInterval,
          favoritesListMode: widget.favoritesListMode,
          onRemovedFromFavorites: widget.onRemovedFromFavorites,
        );

        if (widget.shrinkWrap) {
          return Padding(
            padding: widget.padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: rows,
            ),
          );
        }

        return ListView(
          padding: widget.padding,
          physics: widget.physics,
          children: rows,
        );
      },
    );
  }
}

/// Список объявлений — полная ширина, одна карточка в ряд (поиск).
class AdListingList extends StatefulWidget {
  const AdListingList({
    super.key,
    required this.ads,
    this.padding = const EdgeInsets.fromLTRB(
      AdListingCardLayout.pagePaddingH,
      AdListingCardLayout.gridTopPadding,
      AdListingCardLayout.pagePaddingH,
      0,
    ),
    this.physics,
    this.shrinkWrap = false,
    this.favoritesListMode = false,
    this.onRemovedFromFavorites,
    this.inlineAdInterval = 0,
  });

  final List<Map<String, dynamic>> ads;
  final EdgeInsetsGeometry padding;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool favoritesListMode;
  final VoidCallback? onRemovedFromFavorites;

  /// Через сколько карточек ставить рекламный баннер. 0 — без рекламы.
  final int inlineAdInterval;

  @override
  State<AdListingList> createState() => _AdListingListState();
}

class _AdListingListState extends State<AdListingList> with _InlineAdSlots {
  @override
  Widget build(BuildContext context) {
    final visible = adsWithListingPhotos(widget.ads);
    final entries = withAdSlots(visible, widget.inlineAdInterval);
    return LayoutBuilder(
      builder: (context, constraints) {
        final m = AdListingGridMetrics.forFullWidth(constraints.maxWidth);
        return ListView.separated(
          padding: widget.padding,
          shrinkWrap: widget.shrinkWrap,
          physics: widget.physics ??
              (widget.shrinkWrap ? const NeverScrollableScrollPhysics() : null),
          itemCount: entries.length,
          separatorBuilder: (_, _) => SizedBox(height: m.gap),
          itemBuilder: (context, i) {
            final entry = entries[i];
            if (entry is _AdSlotEntry) {
              return _adTile(entry.slot, m, fullWidth: true);
            }
            return _tile(
              ad: entry as Map<String, dynamic>,
              metrics: m,
              favoritesListMode: widget.favoritesListMode,
              onRemovedFromFavorites: widget.onRemovedFromFavorites,
            );
          },
        );
      },
    );
  }
}

/// Сетка объявлений внутри [CustomScrollView].
class AdListingSliverGrid extends StatefulWidget {
  const AdListingSliverGrid({
    super.key,
    required this.ads,
    this.padding = const EdgeInsets.fromLTRB(
      AdListingCardLayout.pagePaddingH,
      AdListingCardLayout.gridTopPadding,
      AdListingCardLayout.pagePaddingH,
      0,
    ),
    this.inlineAdInterval = 0,
  });

  final List<Map<String, dynamic>> ads;
  final EdgeInsetsGeometry padding;

  /// Через сколько объявлений ставить полный баннер. 0 — без рекламы.
  final int inlineAdInterval;

  @override
  State<AdListingSliverGrid> createState() => _AdListingSliverGridState();
}

class _AdListingSliverGridState extends State<AdListingSliverGrid>
    with _InlineAdSlots {
  @override
  Widget build(BuildContext context) {
    final visible = adsWithListingPhotos(widget.ads);
    return SliverPadding(
      padding: widget.padding,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final m = AdListingGridMetrics.forWidth(constraints.crossAxisExtent);
          final rows = buildGridRows(
            visible: visible,
            m: m,
            step: widget.inlineAdInterval,
          );
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, i) => rows[i],
              childCount: rows.length,
            ),
          );
        },
      ),
    );
  }
}

Widget _tile({
  required Map<String, dynamic> ad,
  required AdListingGridMetrics metrics,
  bool favoritesListMode = false,
  VoidCallback? onRemovedFromFavorites,
}) {
  return SizedBox(
    height: metrics.tileHeight,
    child: DastrassAdListingCard(
      ad: ad,
      mediaHeight: metrics.mediaHeight,
      bodyHeight: metrics.bodyHeight,
      favoritesListMode: favoritesListMode,
      onRemovedFromFavorites: onRemovedFromFavorites,
    ),
  );
}

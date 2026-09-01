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

  /// Через сколько карточек ставить рекламную плитку. 0 — без рекламы.
  final int inlineAdInterval;

  @override
  State<AdListingGrid> createState() => _AdListingGridState();
}

class _AdListingGridState extends State<AdListingGrid> with _InlineAdSlots {
  @override
  Widget build(BuildContext context) {
    final visible = adsWithListingPhotos(widget.ads);
    final entries = withAdSlots(visible, widget.inlineAdInterval);
    return LayoutBuilder(
      builder: (context, constraints) {
        final m = AdListingGridMetrics.forWidth(constraints.maxWidth);
        return GridView.builder(
          padding: widget.padding,
          shrinkWrap: widget.shrinkWrap,
          physics: widget.physics ??
              (widget.shrinkWrap ? const NeverScrollableScrollPhysics() : null),
          gridDelegate: _gridDelegate(m),
          itemCount: entries.length,
          itemBuilder: (context, i) {
            final entry = entries[i];
            if (entry is _AdSlotEntry) {
              return _adTile(entry.slot, m);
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

class _AdSlotEntry {
  const _AdSlotEntry(this.slot);
  final int slot;
}

/// Вставка рекламных плиток между карточками для всех раскладок списка.
mixin _InlineAdSlots<T extends StatefulWidget> on State<T> {
  /// Позиции, где рекламы не оказалось — плитку больше не строим, чтобы
  /// на её месте не осталось пустого прямоугольника.
  final _emptyAdSlots = <int>{};

  /// Карточки и рекламные плитки в порядке вывода. [step] == 0 — без рекламы.
  List<Object> withAdSlots(List<Map<String, dynamic>> visible, int step) {
    final out = <Object>[];
    for (var i = 0; i < visible.length; i++) {
      final isAdSlot = step > 0 && i > 0 && i % step == 0;
      if (isAdSlot && !_emptyAdSlots.contains(i)) {
        out.add(_AdSlotEntry(i));
      }
      out.add(visible[i]);
    }
    return out;
  }

  Widget _adTile(int slot, AdListingGridMetrics m) {
    return SizedBox(
      height: m.tileHeight,
      child: YandexAdSlot(
        key: ValueKey('listing-ad-$slot'),
        unitId: YandexAdsConfig.listUnitId,
        height: m.tileHeight,
        placeholder: AdCardSkeleton(mediaHeight: m.mediaHeight),
        onFailed: () {
          if (mounted) setState(() => _emptyAdSlots.add(slot));
        },
      ),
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

  /// Через сколько карточек ставить рекламную плитку. 0 — без рекламы.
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
          separatorBuilder: (_, __) => SizedBox(height: m.gap),
          itemBuilder: (context, i) {
            final entry = entries[i];
            if (entry is _AdSlotEntry) return _adTile(entry.slot, m);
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

  /// Через сколько карточек ставить рекламную плитку. 0 — без рекламы.
  final int inlineAdInterval;

  @override
  State<AdListingSliverGrid> createState() => _AdListingSliverGridState();
}

class _AdListingSliverGridState extends State<AdListingSliverGrid>
    with _InlineAdSlots {
  @override
  Widget build(BuildContext context) {
    final visible = adsWithListingPhotos(widget.ads);
    final entries = withAdSlots(visible, widget.inlineAdInterval);
    return SliverPadding(
      padding: widget.padding,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final m = AdListingGridMetrics.forWidth(constraints.crossAxisExtent);
          return SliverGrid(
            gridDelegate: _gridDelegate(m),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final entry = entries[i];
                if (entry is _AdSlotEntry) return _adTile(entry.slot, m);
                return _tile(ad: entry as Map<String, dynamic>, metrics: m);
              },
              childCount: entries.length,
            ),
          );
        },
      ),
    );
  }
}

SliverGridDelegateWithFixedCrossAxisCount _gridDelegate(AdListingGridMetrics m) {
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    mainAxisSpacing: m.gap,
    crossAxisSpacing: m.gap,
    mainAxisExtent: m.tileHeight,
  );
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

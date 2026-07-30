import 'package:flutter/material.dart';

import 'ad_listing_layout.dart';
import 'dastrass_mobile_tab_bar.dart';

/// Шиммер мисли [frontend] `.home-skel` / расми skeleton.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 12,
  });

  final double? width;
  final double? height;
  final double borderRadius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? const Color(0xFF1A2233) : const Color(0xFFE8ECF2);
    final highlight = dark ? const Color(0xFF2A3448) : const Color(0xFFF5F7FA);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 - _ctrl.value * 2, -0.35),
              end: Alignment(1.0 - _ctrl.value * 2, 0.35),
              colors: [base, highlight, base],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
        );
      },
    );
  }
}

/// Карточкаи эълон — медиа + 2 хати матн.
class AdCardSkeleton extends StatelessWidget {
  const AdCardSkeleton({super.key, required this.mediaHeight});

  final double mediaHeight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShimmerBox(height: mediaHeight, borderRadius: 12),
        const SizedBox(height: 8),
        const ShimmerBox(height: 12, borderRadius: 6),
        const SizedBox(height: 6),
        const ShimmerBox(height: 10, width: 88, borderRadius: 5),
      ],
    );
  }
}

/// Грид 2 сутун — барои хона / доскаи категория.
class AdsGridSkeleton extends StatelessWidget {
  const AdsGridSkeleton({
    super.key,
    this.itemCount = 6,
    this.padding,
    this.asSliver = false,
  });

  final int itemCount;
  final EdgeInsetsGeometry? padding;
  final bool asSliver;

  @override
  Widget build(BuildContext context) {
    final pad = padding ??
        const EdgeInsets.fromLTRB(
          AdListingCardLayout.pagePaddingH,
          AdListingCardLayout.gridTopPadding,
          AdListingCardLayout.pagePaddingH,
          8,
        );

    Widget grid(double width) {
      final gap = AdListingCardLayout.gridGap;
      final cellW = (width - gap) / 2;
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: gap,
          mainAxisSpacing: gap,
          mainAxisExtent: cellW + 42,
        ),
        itemBuilder: (_, __) => AdCardSkeleton(mediaHeight: cellW),
      );
    }

    if (asSliver) {
      final EdgeInsets edge = switch (pad) {
        EdgeInsets e => e,
        _ => const EdgeInsets.fromLTRB(
            AdListingCardLayout.pagePaddingH,
            AdListingCardLayout.gridTopPadding,
            AdListingCardLayout.pagePaddingH,
            8,
          ),
      };
      return SliverPadding(
        padding: edge,
        sliver: SliverLayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.crossAxisExtent;
            final gap = AdListingCardLayout.gridGap;
            final cellW = (width - gap) / 2;
            return SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: gap,
                mainAxisSpacing: gap,
                mainAxisExtent: cellW + 42,
              ),
              delegate: SliverChildBuilderDelegate(
                (_, __) => AdCardSkeleton(mediaHeight: cellW),
                childCount: itemCount,
              ),
            );
          },
        ),
      );
    }

    return Padding(
      padding: pad,
      child: LayoutBuilder(
        builder: (context, c) => grid(c.maxWidth),
      ),
    );
  }
}

/// Reels — экранҳои пурра бо шиммер (мисли расми 3).
class ReelsFeedSkeleton extends StatelessWidget {
  const ReelsFeedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0A0A0B),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ShimmerBox(borderRadius: 0),
          Positioned(
            left: 16,
            right: 88,
            bottom: 28 + MediaQuery.viewPaddingOf(context).bottom,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(height: 22, width: 120, borderRadius: 8),
                SizedBox(height: 10),
                ShimmerBox(height: 16, width: 220, borderRadius: 8),
                SizedBox(height: 10),
                ShimmerBox(height: 12, width: 90, borderRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Хомаи экран: категорияҳо + гриди эълонҳо (мисли расми skeleton).
class HomePageSkeleton extends StatelessWidget {
  const HomePageSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, kTabScrollBottomPadding),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        // Қаторҳои категория (2×3).
        Row(
          children: List.generate(
            3,
            (i) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 6, right: i == 2 ? 0 : 6),
                child: const Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1,
                      child: ShimmerBox(borderRadius: 14),
                    ),
                    SizedBox(height: 6),
                    ShimmerBox(height: 10, width: 56, borderRadius: 5),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(
            3,
            (i) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(left: i == 0 ? 0 : 6, right: i == 2 ? 0 : 6),
                child: const Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 1.15,
                      child: ShimmerBox(borderRadius: 14),
                    ),
                    SizedBox(height: 6),
                    ShimmerBox(height: 10, width: 48, borderRadius: 5),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: ShimmerBox(height: 18, width: 140, borderRadius: 6),
        ),
        const SizedBox(height: 10),
        const AdsGridSkeleton(
          itemCount: 6,
          padding: EdgeInsets.symmetric(horizontal: 4),
        ),
      ],
    );
  }
}

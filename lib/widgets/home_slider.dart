import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/dastrass_api.dart';
import '../services/yandex_ads_config.dart';
import '../utils/ad_format.dart';
import '../utils/image_quality.dart';
import 'shimmer_skeleton.dart';
import 'yandex_ad_slot.dart';

/// Слайдерҳои асосӣ + рекламаи Яндекс дар як карусел (ба навбат).
class HomeSlider extends StatefulWidget {
  const HomeSlider({super.key});

  /// ~390×178 — ҳамон aspect мисли веб.
  static const double aspect = 178 / 390;

  @override
  State<HomeSlider> createState() => _HomeSliderState();
}

class _HomeSliderState extends State<HomeSlider> {
  List<Map<String, dynamic>> _slides = [];
  bool _loaded = false;
  bool _adFailed = false;
  int _index = 0;
  Timer? _auto;
  late final PageController _page;

  @override
  void initState() {
    super.initState();
    _page = PageController();
    _load();
  }

  @override
  void dispose() {
    _auto?.cancel();
    _page.dispose();
    super.dispose();
  }

  bool get _includeAd =>
      YandexAdsConfig.isSupported &&
      YandexAdsConfig.homeBannerUnitId.isNotEmpty &&
      !_adFailed;

  int get _pageCount => _slides.length + (_includeAd ? 1 : 0);

  bool get _isAdPage => _includeAd && _index == _slides.length;

  Future<void> _load() async {
    try {
      final raw = await DastrassApi.instance.homeSlides();
      final list = <Map<String, dynamic>>[];
      for (final e in raw) {
        if (e is! Map) continue;
        final m = Map<String, dynamic>.from(e);
        final url = normalizeMediaUrl('${m['image_url'] ?? ''}');
        if (url.isEmpty) continue;
        m['image_url'] = url;
        list.add(m);
      }
      if (!mounted) return;
      setState(() {
        _slides = list;
        _loaded = true;
        _index = 0;
      });
      _restartAuto();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _slides = [];
        _loaded = true;
      });
      _restartAuto();
    }
  }

  void _restartAuto() {
    _auto?.cancel();
    if (_pageCount <= 1) return;
    final wait = _isAdPage
        ? const Duration(seconds: 8)
        : const Duration(seconds: 5);
    _auto = Timer(wait, () {
      if (!mounted || !_page.hasClients) return;
      final next = (_index + 1) % _pageCount;
      _page.animateToPage(
        next,
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _onAdFailed() {
    if (_adFailed) return;
    final wasOnAd = _isAdPage;
    setState(() {
      _adFailed = true;
      if (wasOnAd) _index = 0;
    });
    if (wasOnAd && _page.hasClients && _slides.isNotEmpty) {
      _page.jumpToPage(0);
    }
    _restartAuto();
  }

  Future<void> _openLink(String? raw) async {
    final link = (raw ?? '').trim();
    if (link.isEmpty) return;
    if (link.startsWith('http://') || link.startsWith('https://')) {
      final uri = Uri.tryParse(link);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return;
    }
    final path = link.startsWith('/') ? link : '/$link';
    if (!mounted) return;
    context.push(path);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxWidth * HomeSlider.aspect;
          if (!_loaded) {
            return ShimmerBox(height: h, borderRadius: 16);
          }

          final count = _pageCount;
          if (count == 0) {
            return _FallbackBanner(height: h);
          }

          final cacheW =
              imageMemCachePixels(context, constraints.maxWidth, scale: 1.5);
          final dark = Theme.of(context).brightness == Brightness.dark;

          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: double.infinity,
              height: h,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PageView.builder(
                    controller: _page,
                    itemCount: count,
                    onPageChanged: (i) {
                      setState(() => _index = i);
                      _restartAuto();
                    },
                    itemBuilder: (context, i) {
                      // Реклама — дар худи саҳифаи PageView (на opacity:0 overlay),
                      // то PlatformView/Yandex боэътимод load шавад.
                      if (_includeAd && i == _slides.length) {
                        return ColoredBox(
                          color: dark
                              ? const Color(0xFF1A2235)
                              : const Color(0xFFF0F2F5),
                          child: YandexAdSlot(
                            key: const ValueKey('home-carousel-ad'),
                            unitId: YandexAdsConfig.homeBannerUnitId,
                            height: h,
                            fillSlot: true,
                            fitCreativeHeight: false,
                            borderRadius: 0,
                            decorate: false,
                            placeholder: ShimmerBox(
                              height: h,
                              borderRadius: 0,
                            ),
                            onFailed: _onAdFailed,
                          ),
                        );
                      }

                      final s = _slides[i];
                      final url = '${s['image_url'] ?? ''}';
                      return GestureDetector(
                        onTap: () => _openLink('${s['link_url'] ?? ''}'),
                        child: CachedNetworkImage(
                          imageUrl: url,
                          cacheKey: url,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: h,
                          memCacheWidth: cacheW,
                          filterQuality: FilterQuality.high,
                          fadeInDuration: const Duration(milliseconds: 200),
                          placeholder: (context, url) =>
                              ShimmerBox(height: h, borderRadius: 0),
                          errorWidget: (context, url, error) => ColoredBox(
                            color: const Color(0xFF0B1220),
                            child: Center(
                              child: Text(
                                '${s['title'] ?? 'DASRASS'}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 22,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (count > 1)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 10,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(count, (i) {
                          final active = i == _index;
                          final isAdDot = _includeAd && i == _slides.length;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: active ? 16 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active
                                  ? (isAdDot
                                      ? const Color(0xFFFFCC00)
                                      : Colors.white)
                                  : Colors.white.withValues(alpha: 0.45),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          );
                        }),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FallbackBanner extends StatelessWidget {
  const _FallbackBanner({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: const ColoredBox(
          color: Color(0xFF0B1220),
          child: Center(
            child: Text(
              'DASRASS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 28,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

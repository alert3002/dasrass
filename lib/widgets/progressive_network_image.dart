import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../utils/ad_format.dart';
import '../utils/image_quality.dart';
import 'ad_no_photo_placeholder.dart';
import 'shimmer_skeleton.dart';

/// Фоновая загрузка URL в disk-cache (без BuildContext).
class AdImagePrefetch {
  AdImagePrefetch._();

  static final _seen = <String>{};

  static void prefetchFromAds(Iterable<dynamic> ads) {
    final urls = <String>[];
    for (final item in ads) {
      if (item is! Map) continue;
      final url = resolveAdImageUrl(Map<String, dynamic>.from(item));
      if (url.isNotEmpty && _seen.add(url)) urls.add(url);
    }
    if (urls.isEmpty) return;
    unawaited(_downloadAll(urls));
  }

  static void prefetchUrls(Iterable<String> urls) {
    final batch = <String>[];
    for (final url in urls) {
      final u = url.trim();
      if (u.isNotEmpty && _seen.add(u)) batch.add(u);
    }
    if (batch.isEmpty) return;
    unawaited(_downloadAll(batch));
  }

  static Future<void> _downloadAll(List<String> urls) async {
    final cache = DefaultCacheManager();
    for (final url in urls) {
      try {
        await cache.downloadFile(url);
      } catch (_) {}
    }
  }
}

/// Сначала превью (из кэша/быстрый decode), затем полное качество с fade.
class ProgressiveNetworkImage extends StatelessWidget {
  const ProgressiveNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
    this.previewCacheWidth,
    this.fullCacheWidth,
    this.progressive = false,
    this.fadeInDuration = const Duration(milliseconds: 280),
  });

  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;
  final int? previewCacheWidth;
  final int? fullCacheWidth;
  final bool progressive;
  final Duration fadeInDuration;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return errorWidget ?? const SizedBox.shrink();
    }

    final previewW =
        previewCacheWidth ?? imageMemCacheForWidth(context, width, scale: 1.15);
    final loading =
        placeholder ?? ImageLoadingPlaceholder(width: width, height: height);
    final onError = errorWidget ?? loading;

    Widget image({
      required int? memCacheWidth,
      required Duration fadeIn,
      required Widget Function(BuildContext, String) placeholderBuilder,
      required Widget Function(BuildContext, String, Object) errorBuilder,
    }) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: fit,
        width: width,
        height: height,
        alignment: alignment,
        memCacheWidth: memCacheWidth,
        filterQuality: FilterQuality.high,
        fadeInDuration: fadeIn,
        fadeOutDuration: Duration.zero,
        placeholder: placeholderBuilder,
        errorWidget: errorBuilder,
      );
    }

    final useProgressive =
        progressive && (fullCacheWidth == null || fullCacheWidth != previewW);

    final content = useProgressive
        ? Stack(
            fit: StackFit.passthrough,
            alignment: Alignment.center,
            children: [
              image(
                memCacheWidth: previewW,
                fadeIn: Duration.zero,
                placeholderBuilder: (_, __) => loading,
                errorBuilder: (_, __, ___) => onError,
              ),
              image(
                // null = full source resolution (gallery / hero).
                memCacheWidth: fullCacheWidth,
                fadeIn: fadeInDuration,
                placeholderBuilder: (_, __) => const SizedBox.shrink(),
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ],
          )
        : image(
            memCacheWidth: previewW,
            fadeIn: fadeInDuration,
            placeholderBuilder: (_, __) => loading,
            errorBuilder: (_, __, ___) => onError,
          );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: content);
    }
    return content;
  }
}

/// Шиммер то дами кушода шудани расм (мисли расми skeleton).
class ImageLoadingPlaceholder extends StatelessWidget {
  const ImageLoadingPlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.light = false,
  });

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final r = borderRadius;
    final radius = r == null
        ? 0.0
        : (r.topLeft.x + r.topRight.x + r.bottomLeft.x + r.bottomRight.x) / 4;

    return SizedBox(
      width: width,
      height: height,
      child: ShimmerBox(
        width: width,
        height: height,
        borderRadius: radius,
      ),
    );
  }
}

/// Фото в карточке объявления (главная, категории, похожие).
class AdListingImage extends StatelessWidget {
  const AdListingImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return const AdNoPhotoPlaceholder.expand();
    }

    // Half-screen card ≈ screen/2; extra scale for BoxFit.cover.
    final cacheW = imageMemCacheForWidth(
      context,
      width ?? MediaQuery.sizeOf(context).width * 0.5,
      scale: 1.5,
    );

    return ProgressiveNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      width: width,
      height: height,
      borderRadius: borderRadius,
      previewCacheWidth: cacheW,
      placeholder: ImageLoadingPlaceholder(
        width: width,
        height: height,
        borderRadius: borderRadius,
      ),
      errorWidget: const AdNoPhotoPlaceholder.expand(),
    );
  }
}

/// Галерея объявления: превью сразу, полное качество поверх.
class AdGalleryImage extends StatelessWidget {
  const AdGalleryImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
    this.backgroundColor,
    this.errorChild,
  });

  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Widget? errorChild;

  @override
  Widget build(BuildContext context) {
    final previewW = imageMemCacheForWidth(context, width, scale: 1.0);

    return ColoredBox(
      color: backgroundColor ?? Colors.transparent,
      child: ProgressiveNetworkImage(
        imageUrl: imageUrl,
        fit: fit,
        width: width,
        height: height,
        previewCacheWidth: previewW,
        fullCacheWidth: null,
        progressive: true,
        placeholder: ImageLoadingPlaceholder(
          width: width,
          height: height,
          light: backgroundColor != null,
        ),
        errorWidget: errorChild,
      ),
    );
  }
}

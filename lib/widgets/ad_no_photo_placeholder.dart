import 'package:flutter/material.dart';

import 'progressive_network_image.dart';

/// Нейтральный фон для объявлений без фото (без иконки-камеры).
class AdNoPhotoPlaceholder extends StatelessWidget {
  const AdNoPhotoPlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
  });

  const AdNoPhotoPlaceholder.expand({
    super.key,
    this.borderRadius,
  })  : width = null,
        height = null;

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return ImageLoadingPlaceholder(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );
  }
}

/// Миниатюра объявления: фото или нейтральная иконка.
class AdPhotoThumb extends StatelessWidget {
  const AdPhotoThumb({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(10)),
    this.fit = BoxFit.cover,
    this.memCacheWidth,
  });

  final String imageUrl;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final BoxFit fit;
  final int? memCacheWidth;

  @override
  Widget build(BuildContext context) {
    final fallback = AdNoPhotoPlaceholder(
      width: width,
      height: height,
      borderRadius: borderRadius,
    );

    if (imageUrl.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        width: width,
        height: height,
        child: ProgressiveNetworkImage(
          imageUrl: imageUrl,
          fit: fit,
          width: width,
          height: height,
          previewCacheWidth: memCacheWidth,
          placeholder: ImageLoadingPlaceholder(
            width: width,
            height: height,
            borderRadius: borderRadius,
          ),
          errorWidget: fallback,
        ),
      ),
    );
  }
}

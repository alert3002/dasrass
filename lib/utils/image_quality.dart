import 'package:flutter/material.dart';

/// Pixel size for [CachedNetworkImage.memCacheWidth] / [memCacheHeight].
///
/// Uses device pixel ratio so Android/iOS decode sharp enough for retina.
/// [scale] > 1 helps [BoxFit.cover] (crop) and slight transforms stay crisp.
int imageMemCachePixels(
  BuildContext context,
  double logicalSize, {
  double scale = 1.25,
  int min = 128,
  int max = 2048,
}) {
  final dpr = MediaQuery.devicePixelRatioOf(context);
  final size = logicalSize.isFinite && logicalSize > 0
      ? logicalSize
      : MediaQuery.sizeOf(context).width;
  return (size * dpr * scale).round().clamp(min, max);
}

/// Full-bleed / infinity width → screen width in device pixels.
int imageMemCacheForWidth(
  BuildContext context,
  double? logicalWidth, {
  double scale = 1.25,
  int min = 128,
  int max = 2048,
}) {
  final w = (logicalWidth != null && logicalWidth.isFinite && logicalWidth > 0)
      ? logicalWidth
      : MediaQuery.sizeOf(context).width;
  return imageMemCachePixels(context, w, scale: scale, min: min, max: max);
}

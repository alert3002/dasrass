import 'package:flutter/material.dart';

/// Логотип — расми 2 (D), гирд, ҳалқа = ранги бренд #005BFE.
class DastrassLogo extends StatelessWidget {
  const DastrassLogo({
    super.key,
    this.onTap,
    this.height = 40,
    this.maxWidth = 40,
    this.semanticLabel = 'dastrass',
    this.borderRadius = 999,
  });

  final VoidCallback? onTap;
  final double height;
  final double maxWidth;
  final String semanticLabel;
  final double borderRadius;

  static const String assetPath = 'assets/images/logo1.png';
  static const Color brand = Color(0xFF005BFE);

  @override
  Widget build(BuildContext context) {
    final size = height;
    Widget img = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, _, _) => _WordmarkFallback(height: size),
    );
    // Asset аллакай гирд + ҳалқаи #005BFE; танҳо ClipOval.
    img = ClipOval(child: img);

    Widget child = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth.clamp(size, 180),
        maxHeight: size,
      ),
      child: SizedBox(width: size, height: size, child: img),
    );

    if (onTap != null) {
      child = Semantics(
        label: semanticLabel,
        button: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: child,
        ),
      );
    }

    return child;
  }
}

class _WordmarkFallback extends StatelessWidget {
  const _WordmarkFallback({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: height,
      height: height,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: DastrassLogo.brand,
        shape: BoxShape.circle,
      ),
      child: Text(
        'D',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: height * 0.55,
          color: Colors.white,
          height: 1,
        ),
      ),
    );
  }
}

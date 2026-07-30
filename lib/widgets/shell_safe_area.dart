import 'package:flutter/material.dart';

/// SafeArea барои саҳифаҳои зери [DastrassOuterTabShell].
/// Поёнро футер бо [MediaQuery.padding] ҳал мекунад — ин ҷо `bottom: false`,
/// вагарна дар баъзе телефонҳо отступи холӣ байни контент ва таббар мемонад.
class ShellSafeArea extends StatelessWidget {
  const ShellSafeArea({
    super.key,
    this.top = true,
    this.left = true,
    this.right = true,
    required this.child,
  });

  final bool top;
  final bool left;
  final bool right;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: top,
      left: left,
      right: right,
      bottom: false,
      child: child,
    );
  }
}

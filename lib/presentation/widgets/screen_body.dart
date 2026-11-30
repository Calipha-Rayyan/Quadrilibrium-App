import 'package:flutter/material.dart';

/// Keeps screen content readable on wide viewports while allowing
/// configurable maxWidth (e.g. 600 for forms/detail, 1120 for Home grid).
class ScreenBody extends StatelessWidget {
  const ScreenBody({super.key, required this.child, this.maxWidth = 600});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}

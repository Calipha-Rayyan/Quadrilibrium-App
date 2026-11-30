import 'package:flutter/material.dart';

import '../../app/theme_tokens.dart';
import 'screen_body.dart';

/// Shared Midnight Aurora / Porcelain Plum screen wrapper with restrained top
/// aurora radial glow, [ScreenBody] safe-area centering, and optional bottom
/// navigation.
class AuroraScaffold extends StatelessWidget {
  const AuroraScaffold({
    super.key,
    required this.body,
    this.auroraColor = AppColors.brandViolet,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
    this.maxContentWidth = 600,
  });

  final Widget body;
  final Color auroraColor;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final EdgeInsetsGeometry padding;
  final double maxContentWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      body: Stack(
        children: [
          Positioned(
            top: -120,
            left: -60,
            right: -60,
            height: 320,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.35),
                    radius: 0.85,
                    colors: [
                      auroraColor.withValues(alpha: 0.22),
                      auroraColor.withValues(alpha: 0.06),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          ScreenBody(
            maxWidth: maxContentWidth,
            child: Padding(padding: padding, child: body),
          ),
        ],
      ),
    );
  }
}

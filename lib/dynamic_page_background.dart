import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_palette.dart';

class DynamicPageBackground extends StatelessWidget {
  const DynamicPageBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.pageTop,
            Color.alphaBlend(
              palette.primary.withValues(alpha: 0.14),
              palette.pageBottom,
            ),
            palette.pageBottom,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: -140,
            right: -70,
            child: _GlowOrb(
              size: 260,
              color: palette.primary.withValues(alpha: isDark ? 0.22 : 0.10),
            ),
          ),
          Positioned(
            top: 140,
            left: -90,
            child: _GlowOrb(
              size: 220,
              color: palette.accent.withValues(alpha: isDark ? 0.18 : 0.10),
            ),
          ),
          Positioned(
            right: -40,
            bottom: 90,
            child: _GlowOrb(
              size: 240,
              color:
                  palette.primaryDeep.withValues(alpha: isDark ? 0.14 : 0.07),
            ),
          ),
          Positioned(
            left: 26,
            right: 26,
            top: 118,
            child: IgnorePointer(
              child: Transform.rotate(
                angle: -0.06,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: isDark ? 0.08 : 0.18),
                        Colors.transparent,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: isDark ? 0.05 : 0.14),
                      Colors.transparent,
                      Colors.black.withValues(alpha: isDark ? 0.08 : 0.03),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    stops: const [0, 0.52, 1],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 42, sigmaY: 42),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
      ),
    );
  }
}

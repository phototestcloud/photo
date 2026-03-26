import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.width = 280,
    this.heroTag,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
    this.borderRadius = 28,
  });

  static const String assetPath = 'assets/branding/d_photo_studio_logo.png';

  final double width;
  final Object? heroTag;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final logo = Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [
                  Color(0xFF352F2E),
                  Color(0xFF201B1A),
                ]
              : const [
                  Color(0xFF5B493D),
                  Color(0xFF3C2F27),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark ? const Color(0x66F1D18C) : const Color(0x88F1D18C),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x33100804) : const Color(0x24100804),
            blurRadius: isDark ? 24 : 20,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Image.asset(
        assetPath,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      ),
    );

    if (heroTag == null) {
      return logo;
    }

    return Hero(
      tag: heroTag!,
      child: Material(
        color: Colors.transparent,
        child: logo,
      ),
    );
  }
}

class BrandBadge extends StatelessWidget {
  const BrandBadge({
    super.key,
    this.size = 42,
    this.radius = 16,
  });

  static const String assetPath = 'assets/branding/d_monogram.png';

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? const [
                  Color(0xFF241B17),
                  Color(0xFF18110E),
                ]
              : const [
                  Color(0xFFFFF9F0),
                  Color(0xFFF2E4CB),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isDark ? const Color(0x44F1D18C) : const Color(0x55D3B07D),
        ),
        boxShadow: [
          BoxShadow(
            color: isDark ? const Color(0x330A0604) : const Color(0x140E0804),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius - 4),
        child: Image.asset(
          assetPath,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}

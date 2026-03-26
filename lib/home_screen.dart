import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'brand_logo.dart';
import 'login_screen.dart';
import 'responsive.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final palette = AppPalette.of(context);
    final responsive = context.responsive;

    return Scaffold(
      backgroundColor: palette.landingTop,
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: palette.landingGradient,
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = responsive.spacing(
                  responsive.isSmallPhone ? 16 : 24,
                );
                final verticalPadding = responsive.spacing(
                  responsive.isSmallPhone ? 14 : 22,
                );
                final cardPadding = responsive.spacing(
                  responsive.isSmallPhone ? 20 : 30,
                );
                final logoWidth = responsive.scale(
                  responsive.isSmallPhone ? 240 : 300,
                  minFactor: 0.85,
                  maxFactor: 1.0,
                );
                final bodySize = responsive.scale(15.5, maxFactor: 1.1);
                final buttonFontSize = responsive.scale(18, maxFactor: 1.08);

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: verticalPadding,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - (verticalPadding * 2),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 460),
                        child: TweenAnimationBuilder<double>(
                          duration: const Duration(milliseconds: 650),
                          curve: Curves.easeOutCubic,
                          tween: Tween(begin: 0, end: 1),
                          builder: (context, value, child) {
                            return Transform.translate(
                              offset: Offset(0, (1 - value) * 26),
                              child: Transform.scale(
                                scale: 0.96 + (value * 0.04),
                                child: Opacity(opacity: value, child: child),
                              ),
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(cardPadding),
                            decoration: palette.softCard(
                              radius: 24,
                              lightBorder: true,
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BrandLogo(
                                  heroTag: 'brand_logo',
                                  width: logoWidth,
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        responsive.isSmallPhone ? 16 : 20,
                                    vertical: responsive.isSmallPhone ? 14 : 18,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'Тавтай морилно уу!\nЗургийн студийн онлайн системд нэвтэрнэ үү',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: bodySize,
                                    height: 1.45,
                                    color: palette.ink.withValues(
                                      alpha: 0.72,
                                    ),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: responsive.spacing(18)),
                                Wrap(
                                  alignment: WrapAlignment.center,
                                  spacing: responsive.spacing(8),
                                  runSpacing: responsive.spacing(8),
                                  children: const [
                                    _LandingChip(
                                      icon: Icons.calendar_month_rounded,
                                      label: 'Book sessions',
                                    ),
                                    _LandingChip(
                                      icon: Icons.chat_bubble_rounded,
                                      label: 'Studio chat',
                                    ),
                                    _LandingChip(
                                      icon: Icons.auto_fix_high_rounded,
                                      label: 'Quick edits',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 32),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primary,
                                      foregroundColor: Colors.white,
                                      shadowColor:
                                          primary.withValues(alpha: 0.16),
                                      elevation: 2,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: responsive.spacing(18),
                                        vertical: responsive.spacing(15),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) => const LoginScreen(),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.login_rounded,
                                      size: 22,
                                    ),
                                    label: Text(
                                      'Нэвтрэх / Бүртгүүлэх',
                                      style: TextStyle(
                                        fontSize: buttonFontSize,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.1,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _LandingChip extends StatelessWidget {
  const _LandingChip({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: palette.panel.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: palette.line.withValues(alpha: 0.86),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: palette.primaryDeep),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: palette.ink.withValues(alpha: 0.82),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

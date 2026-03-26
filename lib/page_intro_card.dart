import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'brand_logo.dart';

class PageIntroCard extends StatelessWidget {
  const PageIntroCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.highlights = const [],
    this.action,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> highlights;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 520;

        final badgeColumn = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandBadge(size: 56, radius: 20),
            const SizedBox(height: 12),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: isDark ? 0.18 : 0.14),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: palette.primary.withValues(alpha: 0.22),
                ),
              ),
              child: Icon(
                icon,
                color: palette.primaryDeep,
                size: 28,
              ),
            ),
          ],
        );

        final textColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: isDark ? 0.18 : 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                eyebrow.toUpperCase(),
                style: TextStyle(
                  color: palette.primaryDeep,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                color: palette.ink,
                fontSize: compact ? 24 : 28,
                fontWeight: FontWeight.w800,
                height: 1.08,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: TextStyle(
                color: palette.ink.withValues(alpha: 0.72),
                fontSize: 14.5,
                height: 1.45,
              ),
            ),
            if (highlights.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: highlights
                    .map(
                      (item) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: palette.panel.withValues(alpha: 0.82),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: palette.line.withValues(alpha: 0.9),
                          ),
                        ),
                        child: Text(
                          item,
                          style: TextStyle(
                            color: palette.ink.withValues(alpha: 0.82),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        );

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                palette.panel.withValues(alpha: 0.97),
                Color.alphaBlend(
                  palette.accent.withValues(alpha: isDark ? 0.12 : 0.08),
                  palette.panel.withValues(alpha: 0.94),
                ),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: palette.panelRadius(30),
            border: Border.all(
              color: palette.line.withValues(alpha: 0.86),
            ),
            boxShadow: [
              BoxShadow(
                color: palette.shadow.withValues(alpha: isDark ? 0.54 : 0.24),
                blurRadius: 28,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (compact) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: textColumn),
                    const SizedBox(width: 14),
                    badgeColumn,
                  ],
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: textColumn),
                    const SizedBox(width: 24),
                    badgeColumn,
                  ],
                ),
              if (action != null) ...[
                const SizedBox(height: 18),
                action!,
              ],
            ],
          ),
        );
      },
    );
  }
}

import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'brand_logo.dart';

class ModernAppBar extends StatelessWidget implements PreferredSizeWidget {
  static const double height = 86;

  const ModernAppBar({
    super.key,
    this.titleText,
    this.title,
    this.subtitleText,
    this.titleIcon,
    this.actions,
    this.leading,
    this.centerTitle = false,
    this.automaticallyImplyLeading = true,
    this.foregroundColor,
    this.backgroundColor,
    this.showBrandBadge = true,
  }) : assert(titleText != null || title != null);

  final String? titleText;
  final Widget? title;
  final String? subtitleText;
  final IconData? titleIcon;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;
  final bool automaticallyImplyLeading;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool showBrandBadge;

  static double contentTopInset(BuildContext context, {double extra = 12}) {
    return MediaQuery.paddingOf(context).top + height + extra;
  }

  @override
  Size get preferredSize => const Size.fromHeight(height);

  Widget _buildTitle(
      BuildContext context, AppPaletteData palette, Color color) {
    if (title != null) {
      if (!showBrandBadge && titleIcon == null) {
        return title!;
      }

      return Row(
        children: [
          if (showBrandBadge) ...[
            const BrandBadge(size: 38, radius: 14),
            const SizedBox(width: 12),
          ],
          if (titleIcon != null) ...[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: palette.primary.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(titleIcon, color: palette.primaryDeep, size: 18),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(child: title!),
        ],
      );
    }

    final subtitle = subtitleText;
    final icon = titleIcon;
    if (subtitle == null && icon == null && !showBrandBadge) {
      return Text(
        titleText!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Row(
      children: [
        if (showBrandBadge) ...[
          const BrandBadge(size: 38, radius: 14),
          const SizedBox(width: 12),
        ],
        if (icon != null) ...[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: palette.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: palette.primaryDeep, size: 18),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleText!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: subtitle == null ? 20 : 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.2,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color.withValues(alpha: 0.62),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final barForeground = foregroundColor ?? palette.ink;
    final barBackground = backgroundColor ?? palette.panel;
    final barRadius = palette.panelRadius(26);

    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: barForeground,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      automaticallyImplyLeading: automaticallyImplyLeading,
      toolbarHeight: preferredSize.height,
      titleSpacing: 16,
      title: _buildTitle(context, palette, barForeground),
      titleTextStyle: TextStyle(
        color: barForeground,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      iconTheme: IconThemeData(
        color: barForeground,
        size: 22,
      ),
      actionsIconTheme: IconThemeData(
        color: barForeground,
        size: 22,
      ),
      leading: leading,
      actions: actions == null ? null : [...actions!, const SizedBox(width: 6)],
      flexibleSpace: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: barRadius,
              boxShadow: [
                BoxShadow(
                  color: palette.shadow.withValues(alpha: 0.9),
                  blurRadius: 28,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: barRadius,
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        barBackground.withValues(alpha: 0.96),
                        barBackground.withValues(alpha: 0.88),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: barRadius,
                    border: Border.all(
                      color: palette.line.withValues(alpha: 0.72),
                    ),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

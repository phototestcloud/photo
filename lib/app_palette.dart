import 'package:flutter/material.dart';

@immutable
class AppPaletteData extends ThemeExtension<AppPaletteData> {
  const AppPaletteData({
    required this.primary,
    required this.primaryDeep,
    required this.accent,
    required this.ink,
    required this.paper,
    required this.panel,
    required this.line,
    required this.onGradient,
    required this.onGradientMuted,
    required this.softCardBorder,
    required this.softCardHighlightBorder,
    required this.frostedFill,
    required this.frostedBorder,
    required this.inputFill,
    required this.messageIncoming,
    required this.messageOutgoing,
    required this.shadow,
    required this.landingTop,
    required this.landingBottom,
    required this.pageTop,
    required this.pageBottom,
  });

  final Color primary;
  final Color primaryDeep;
  final Color accent;
  final Color ink;
  final Color paper;
  final Color panel;
  final Color line;
  final Color onGradient;
  final Color onGradientMuted;
  final Color softCardBorder;
  final Color softCardHighlightBorder;
  final Color frostedFill;
  final Color frostedBorder;
  final Color inputFill;
  final Color messageIncoming;
  final Color messageOutgoing;
  final Color shadow;
  final Color landingTop;
  final Color landingBottom;
  final Color pageTop;
  final Color pageBottom;

  BorderRadius panelRadius([double radius = 22]) => BorderRadius.only(
        topLeft: Radius.circular(radius * 0.38),
        topRight: Radius.circular(radius),
        bottomRight: Radius.circular(radius * 0.38),
        bottomLeft: Radius.circular(radius),
      );

  BorderRadius cardRadius([double radius = 18]) => BorderRadius.only(
        topLeft: Radius.circular(radius * 0.45),
        topRight: Radius.circular(radius),
        bottomRight: Radius.circular(radius * 0.45),
        bottomLeft: Radius.circular(radius),
      );

  BorderRadius controlRadius([double radius = 14]) => BorderRadius.only(
        topLeft: Radius.circular(radius * 0.5),
        topRight: Radius.circular(radius),
        bottomRight: Radius.circular(radius * 0.5),
        bottomLeft: Radius.circular(radius),
      );

  BorderRadius fieldRadius([double radius = 16]) => BorderRadius.only(
        topLeft: Radius.circular(radius * 0.45),
        topRight: Radius.circular(radius),
        bottomRight: Radius.circular(radius * 0.45),
        bottomLeft: Radius.circular(radius),
      );

  BorderRadius navRadius([double radius = 22]) => BorderRadius.only(
        topLeft: Radius.circular(radius * 0.55),
        topRight: Radius.circular(radius),
        bottomRight: Radius.circular(radius * 0.55),
        bottomLeft: Radius.circular(radius),
      );

  LinearGradient get landingGradient => LinearGradient(
        colors: [landingTop, landingBottom],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  LinearGradient get pageGradient => LinearGradient(
        colors: [pageTop, pageBottom],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  BoxDecoration softCard({
    double radius = 22,
    bool lightBorder = false,
  }) {
    return BoxDecoration(
      color: panel,
      borderRadius: panelRadius(radius),
      border: Border.all(
        color: lightBorder ? softCardHighlightBorder : softCardBorder,
      ),
      boxShadow: [
        BoxShadow(
          color: shadow,
          blurRadius: 28,
          offset: const Offset(0, 16),
        ),
      ],
    );
  }

  BoxDecoration frostedPanel({double radius = 18}) {
    return BoxDecoration(
      color: frostedFill,
      borderRadius: cardRadius(radius),
      border: Border.all(color: frostedBorder),
      boxShadow: [
        BoxShadow(
          color: shadow.withValues(alpha: 0.55),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  @override
  AppPaletteData copyWith({
    Color? primary,
    Color? primaryDeep,
    Color? accent,
    Color? ink,
    Color? paper,
    Color? panel,
    Color? line,
    Color? onGradient,
    Color? onGradientMuted,
    Color? softCardBorder,
    Color? softCardHighlightBorder,
    Color? frostedFill,
    Color? frostedBorder,
    Color? inputFill,
    Color? messageIncoming,
    Color? messageOutgoing,
    Color? shadow,
    Color? landingTop,
    Color? landingBottom,
    Color? pageTop,
    Color? pageBottom,
  }) {
    return AppPaletteData(
      primary: primary ?? this.primary,
      primaryDeep: primaryDeep ?? this.primaryDeep,
      accent: accent ?? this.accent,
      ink: ink ?? this.ink,
      paper: paper ?? this.paper,
      panel: panel ?? this.panel,
      line: line ?? this.line,
      onGradient: onGradient ?? this.onGradient,
      onGradientMuted: onGradientMuted ?? this.onGradientMuted,
      softCardBorder: softCardBorder ?? this.softCardBorder,
      softCardHighlightBorder:
          softCardHighlightBorder ?? this.softCardHighlightBorder,
      frostedFill: frostedFill ?? this.frostedFill,
      frostedBorder: frostedBorder ?? this.frostedBorder,
      inputFill: inputFill ?? this.inputFill,
      messageIncoming: messageIncoming ?? this.messageIncoming,
      messageOutgoing: messageOutgoing ?? this.messageOutgoing,
      shadow: shadow ?? this.shadow,
      landingTop: landingTop ?? this.landingTop,
      landingBottom: landingBottom ?? this.landingBottom,
      pageTop: pageTop ?? this.pageTop,
      pageBottom: pageBottom ?? this.pageBottom,
    );
  }

  @override
  AppPaletteData lerp(ThemeExtension<AppPaletteData>? other, double t) {
    if (other is! AppPaletteData) {
      return this;
    }

    return AppPaletteData(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryDeep: Color.lerp(primaryDeep, other.primaryDeep, t) ?? primaryDeep,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      paper: Color.lerp(paper, other.paper, t) ?? paper,
      panel: Color.lerp(panel, other.panel, t) ?? panel,
      line: Color.lerp(line, other.line, t) ?? line,
      onGradient: Color.lerp(onGradient, other.onGradient, t) ?? onGradient,
      onGradientMuted: Color.lerp(onGradientMuted, other.onGradientMuted, t) ??
          onGradientMuted,
      softCardBorder:
          Color.lerp(softCardBorder, other.softCardBorder, t) ?? softCardBorder,
      softCardHighlightBorder: Color.lerp(
            softCardHighlightBorder,
            other.softCardHighlightBorder,
            t,
          ) ??
          softCardHighlightBorder,
      frostedFill: Color.lerp(frostedFill, other.frostedFill, t) ?? frostedFill,
      frostedBorder:
          Color.lerp(frostedBorder, other.frostedBorder, t) ?? frostedBorder,
      inputFill: Color.lerp(inputFill, other.inputFill, t) ?? inputFill,
      messageIncoming: Color.lerp(messageIncoming, other.messageIncoming, t) ??
          messageIncoming,
      messageOutgoing: Color.lerp(messageOutgoing, other.messageOutgoing, t) ??
          messageOutgoing,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
      landingTop: Color.lerp(landingTop, other.landingTop, t) ?? landingTop,
      landingBottom:
          Color.lerp(landingBottom, other.landingBottom, t) ?? landingBottom,
      pageTop: Color.lerp(pageTop, other.pageTop, t) ?? pageTop,
      pageBottom: Color.lerp(pageBottom, other.pageBottom, t) ?? pageBottom,
    );
  }
}

class AppPalette {
  static const AppPaletteData light = AppPaletteData(
    primary: Color(0xFFC79A4C),
    primaryDeep: Color(0xFF7B5B34),
    accent: Color(0xFFE5C89A),
    ink: Color(0xFF45311F),
    paper: Color(0xFFFBF7F0),
    panel: Color(0xFFFFFCF7),
    line: Color(0xFFE6DCCB),
    onGradient: Color(0xFF4B3724),
    onGradientMuted: Color(0xA65A4632),
    softCardBorder: Color(0xFFE4D8C5),
    softCardHighlightBorder: Color(0xCCFFFFFF),
    frostedFill: Color(0xCCFFF9F0),
    frostedBorder: Color(0x88D8C7AB),
    inputFill: Color(0xFFFFFBF5),
    messageIncoming: Color(0xFFFFFCF7),
    messageOutgoing: Color(0xFFC79A4C),
    shadow: Color(0x140E0804),
    landingTop: Color(0xFFFBF6EE),
    landingBottom: Color(0xFFF0E1C7),
    pageTop: Color(0xFFFCF7EF),
    pageBottom: Color(0xFFEAD9BD),
  );

  static const AppPaletteData dark = AppPaletteData(
    primary: Color(0xFFE3B75E),
    primaryDeep: Color(0xFFF2D18A),
    accent: Color(0xFFC08C3F),
    ink: Color(0xFFF7EDD8),
    paper: Color(0xFF120E0C),
    panel: Color(0xFF1B1411),
    line: Color(0xFF463221),
    onGradient: Color(0xFFFFF4E2),
    onGradientMuted: Color(0xCCF0DEBD),
    softCardBorder: Color(0xFF3D2C1D),
    softCardHighlightBorder: Color(0x33FFF1D0),
    frostedFill: Color(0x14FFF2DE),
    frostedBorder: Color(0x24FFD9A3),
    inputFill: Color(0xFF17110E),
    messageIncoming: Color(0xFF201814),
    messageOutgoing: Color(0xFFB47A2A),
    shadow: Color(0x44000000),
    landingTop: Color(0xFF181210),
    landingBottom: Color(0xFF3B2617),
    pageTop: Color(0xFF140F0D),
    pageBottom: Color(0xFF2A1C14),
  );

  static AppPaletteData of(BuildContext context) =>
      Theme.of(context).extension<AppPaletteData>() ?? light;

  static AppPaletteData forBrightness(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;
}

import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color black = Color(0xFF0A0A0A);
  static const Color white = Color(0xFFF5F5F0);
  static const Color g90 = Color(0xFF1A1A1A);
  static const Color g80 = Color(0xFF2A2A2A);
  static const Color g60 = Color(0xFF4A4A4A);
  static const Color g40 = Color(0xFF7A7A7A);
  static const Color g20 = Color(0xFFC0C0C0);
  static const Color accent = Color(0xFFFF0000);

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: 16);
  static const double cardGap = 12.0;

  static ThemeData get darkTheme {
    final TextTheme base = ThemeData.dark(useMaterial3: true).textTheme;
    final ColorScheme colorScheme = const ColorScheme.dark(
      primary: white,
      onPrimary: black,
      secondary: accent,
      onSecondary: white,
      surface: g90,
      onSurface: white,
      error: accent,
      onError: white,
    ).copyWith(
      outline: g60,
      outlineVariant: g80,
      onSurfaceVariant: g40,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: black,
      canvasColor: black,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      colorScheme: colorScheme,
      textTheme: base.copyWith(
        displayLarge: GoogleFonts.bebasNeue(
          color: white,
          fontSize: 72,
          fontWeight: FontWeight.w700,
          height: 0.9,
        ),
        displayMedium: GoogleFonts.bebasNeue(
          color: white,
          fontSize: 48,
          fontWeight: FontWeight.w700,
          height: 0.9,
        ),
        displaySmall: GoogleFonts.bebasNeue(
          color: white,
          fontSize: 36,
          fontWeight: FontWeight.w700,
          height: 0.92,
        ),
        headlineLarge: GoogleFonts.bebasNeue(
          color: white,
          fontSize: 32,
          fontWeight: FontWeight.w700,
          height: 0.95,
        ),
        headlineMedium: GoogleFonts.bebasNeue(
          color: white,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 0.95,
        ),
        titleLarge: GoogleFonts.bebasNeue(
          color: white,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          height: 0.95,
        ),
        titleMedium: GoogleFonts.bebasNeue(
          color: white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 0.95,
        ),
        bodyLarge: GoogleFonts.dmMono(
          color: white,
          fontWeight: FontWeight.w400,
          fontSize: 12,
        ),
        bodyMedium: GoogleFonts.dmMono(
          color: white,
          fontWeight: FontWeight.w400,
          fontSize: 11,
        ),
        bodySmall: GoogleFonts.dmMono(
          color: g40,
          fontWeight: FontWeight.w400,
          fontSize: 10,
        ),
        labelLarge: GoogleFonts.dmMono(
          color: white,
          fontSize: 10,
          fontWeight: FontWeight.w400,
          letterSpacing: 1.5,
        ),
        labelMedium: GoogleFonts.dmMono(
          color: g40,
          fontWeight: FontWeight.w400,
          fontSize: 9,
          letterSpacing: 1.2,
        ),
        labelSmall: GoogleFonts.dmMono(
          color: g40,
          fontWeight: FontWeight.w400,
          fontSize: 9,
          letterSpacing: 1,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: black,
        foregroundColor: white,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: GoogleFonts.dmMono(
          color: g40,
          fontSize: 9,
          fontWeight: FontWeight.w400,
          letterSpacing: 1.5,
        ),
      ),
      cardTheme: const CardThemeData(
        color: black,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
          side: BorderSide(color: g80, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(color: g60, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
        border: const UnderlineInputBorder(
          borderSide: BorderSide(color: g60, width: 1),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: g60, width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: white, width: 1),
        ),
        hintStyle: GoogleFonts.dmMono(
          color: g40,
          letterSpacing: 1.5,
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: black,
        selectedColor: white,
        disabledColor: black,
        side: BorderSide(color: g80, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
        ),
        labelStyle: TextStyle(color: white),
        secondaryLabelStyle: TextStyle(color: black),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      ),
      iconTheme: const IconThemeData(color: white, size: 20),
      listTileTheme: const ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(2)),
          side: BorderSide(color: g80, width: 1),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll<Color>(g60),
        trackColor: WidgetStatePropertyAll<Color>(black),
        thickness: const WidgetStatePropertyAll<double>(3),
        radius: const Radius.circular(2),
      ),
      extensions: const <ThemeExtension<dynamic>>[
        NoirSpacing(
          pagePadding: pagePadding,
          cardGap: cardGap,
          cornerRadius: 2,
        ),
      ],
    );
  }
}

@immutable
class NoirSpacing extends ThemeExtension<NoirSpacing> {
  const NoirSpacing({
    required this.pagePadding,
    required this.cardGap,
    required this.cornerRadius,
  });

  final EdgeInsets pagePadding;
  final double cardGap;
  final double cornerRadius;

  @override
  NoirSpacing copyWith({
    EdgeInsets? pagePadding,
    double? cardGap,
    double? cornerRadius,
  }) {
    return NoirSpacing(
      pagePadding: pagePadding ?? this.pagePadding,
      cardGap: cardGap ?? this.cardGap,
      cornerRadius: cornerRadius ?? this.cornerRadius,
    );
  }

  @override
  NoirSpacing lerp(ThemeExtension<NoirSpacing>? other, double t) {
    if (other is! NoirSpacing) {
      return this;
    }

    return NoirSpacing(
      pagePadding: EdgeInsets.lerp(pagePadding, other.pagePadding, t) ?? pagePadding,
      cardGap: lerpDouble(cardGap, other.cardGap, t) ?? cardGap,
      cornerRadius: lerpDouble(cornerRadius, other.cornerRadius, t) ?? cornerRadius,
    );
  }
}

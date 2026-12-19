// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warm, merchant-trustworthy design tokens for ShopSaathi.
///
/// Designed for readability under bright shop lighting with crisp contrast,
/// generous >=48px touch targets, and clear semantic colors for money & stock.
abstract final class ShopColors {
  // Surfaces
  static const Color canvas = Color(0xFFFAF7F2); // Warm paper canvas
  static const Color surface = Color(0xFFFFFFFF); // Elevated card
  static const Color surfaceMuted = Color(0xFFF3EFE8); // Subtle inset surface
  static const Color border = Color(0xFFE6DFD3); // Crisp hairline border
  static const Color borderStrong = Color(0xFFD2C7B4);

  // Brand
  static const Color primary = Color(0xFF0F5C52); // Deep teal-green
  static const Color primaryDark = Color(0xFF0A4039);
  static const Color primarySoft = Color(0xFFE5F2EF);

  // Semantic
  static const Color amber = Color(0xFFD97706); // Needs Review / Low Stock
  static const Color amberSoft = Color(0xFFFEF3C7);
  static const Color amberBorder = Color(0xFFF59E0B);

  static const Color terracotta = Color(0xFFC2410C); // Overdue / Shortfall
  static const Color terracottaSoft = Color(0xFFFFEDD5);
  static const Color terracottaBorder = Color(0xFFEA580C);

  static const Color forest = Color(0xFF15803D); // Paid / Confirmed / Live
  static const Color forestSoft = Color(0xFFDCFCE7);

  static const Color info = Color(0xFF1D4ED8); // UPI / Neutral Info
  static const Color infoSoft = Color(0xFFDBEAFE);

  // Ink
  static const Color ink = Color(0xFF1C1917);
  static const Color inkSecondary = Color(0xFF57534E);
  static const Color inkMuted = Color(0xFF78716C);
}

abstract final class ShopSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double maxContentWidth = 1120;
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double minTouchHeight = 48;
}

abstract final class ShopTheme {
  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: ShopColors.primary,
      brightness: Brightness.light,
      primary: ShopColors.primary,
      onPrimary: Colors.white,
      primaryContainer: ShopColors.primarySoft,
      onPrimaryContainer: ShopColors.primaryDark,
      secondary: ShopColors.amber,
      onSecondary: Colors.white,
      secondaryContainer: ShopColors.amberSoft,
      onSecondaryContainer: const Color(0xFF78350F),
      error: ShopColors.terracotta,
      onError: Colors.white,
      errorContainer: ShopColors.terracottaSoft,
      onErrorContainer: const Color(0xFF7C2D12),
      surface: ShopColors.surface,
      onSurface: ShopColors.ink,
      onSurfaceVariant: ShopColors.inkSecondary,
      outline: ShopColors.borderStrong,
      outlineVariant: ShopColors.border,
    );

    final baseText = GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: ShopColors.ink,
      displayColor: ShopColors.ink,
    );
    final devanagariFallback = GoogleFonts.notoSans().fontFamily;
    final textTheme = baseText.copyWith(
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(
        height: 1.4,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
      bodyMedium: baseText.bodyMedium?.copyWith(
        height: 1.4,
        color: ShopColors.ink,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
      bodySmall: baseText.bodySmall?.copyWith(
        color: ShopColors.inkSecondary,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
      labelLarge: baseText.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        fontFamilyFallback: [?devanagariFallback, 'sans-serif'],
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ShopColors.canvas,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: ShopColors.canvas,
        foregroundColor: ShopColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        color: ShopColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ShopSpacing.radiusMd),
          side: const BorderSide(color: ShopColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: ShopColors.border,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ShopColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ShopSpacing.radiusSm),
          borderSide: const BorderSide(color: ShopColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ShopSpacing.radiusSm),
          borderSide: const BorderSide(color: ShopColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ShopSpacing.radiusSm),
          borderSide: const BorderSide(color: ShopColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(ShopSpacing.radiusSm),
          borderSide: const BorderSide(color: ShopColors.terracotta),
        ),
        hintStyle: const TextStyle(color: ShopColors.inkMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, ShopSpacing.minTouchHeight),
          backgroundColor: ShopColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ShopSpacing.radiusSm),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, ShopSpacing.minTouchHeight),
          foregroundColor: ShopColors.primary,
          side: const BorderSide(color: ShopColors.borderStrong),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(ShopSpacing.radiusSm),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          foregroundColor: ShopColors.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ShopColors.surface,
        selectedColor: ShopColors.primarySoft,
        side: const BorderSide(color: ShopColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        labelStyle: textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: ShopColors.ink,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: ShopColors.surface,
        indicatorColor: ShopColors.primarySoft,
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? ShopColors.primary : ShopColors.inkSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? ShopColors.primary : ShopColors.inkSecondary,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: ShopColors.surface,
        indicatorColor: ShopColors.primarySoft,
        selectedIconTheme: const IconThemeData(
          color: ShopColors.primary,
          size: 22,
        ),
        unselectedIconTheme: const IconThemeData(
          color: ShopColors.inkSecondary,
          size: 22,
        ),
        selectedLabelTextStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: ShopColors.primary,
        ),
        unselectedLabelTextStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: ShopColors.inkSecondary,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ShopColors.ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
        actionTextColor: const Color(0xFFFCD34D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ShopSpacing.radiusSm),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: ShopColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ShopSpacing.radiusLg),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: ShopColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }

  /// Tabular numeric style for aligned INR rupee amounts and stock quantities.
  static TextStyle tabular(TextStyle? base) {
    return (base ?? const TextStyle()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

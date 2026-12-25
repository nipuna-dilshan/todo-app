import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const primary = Color(0xFF853EFE);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primarySoft = Color(0xFFE9E4FF);
  static const secondary = Color(0xFFF49900);
  static const onSecondary = Color(0xFF221D35);
  static const secondarySoft = Color(0xFFFCE5C4);
  static const tertiary = Color(0xFF00A3DD);
  static const onTertiary = Color(0xFF313131);
  static const tertiarySoft = Color(0xFFD4F1FC);
  static const background = Color(0xFFF6F5FF);
  static const onBackground = Color(0xFF221D35);
  static const surface = Color(0xFFFEFEFF);
  static const onSurface = Color(0xFF221D35);
  static const surfaceSecondary = Color(0xFFEEEBFF);
  static const onSurfaceSecondary = Color(0xFF5F5B6E);
  static const ink = Color(0xFF221D35);
  static const inkSecondary = Color(0xFF5F5B6E);
  static const line = Color(0xFFDDDAEB);
  static const inverse = Color(0xFF2F2054);
  static const onInverse = Color(0xFFFFFFFF);
  static const success = Color(0xFF217B44);
  static const onSuccess = Color(0xFFFFFFFF);
  static const warning = Color(0xFFAB6C00);
  static const onWarning = Color(0xFF0D0D0D);
  static const danger = Color(0xFFBE423F);
  static const onDanger = Color(0xFFFFFFFF);
}

abstract final class AppSpacing {
  static const extraSmall = 4.0;
  static const small = 8.0;
  static const medium = 12.0;
  static const large = 16.0;
  static const extraLarge = 20.0;
  static const section = 24.0;
  static const pageMargin = 20.0;
}

abstract final class AppRadii {
  static const small = 10.0;
  static const medium = 16.0;
  static const large = 20.0;
  static const card = 24.0;
  static const pill = 999.0;
}

abstract final class AppTheme {
  static final ThemeData light = _createLightTheme();

  static ThemeData _createLightTheme() {
    final textTheme = GoogleFonts.plusJakartaSansTextTheme().copyWith(
      displayLarge: GoogleFonts.bricolageGrotesque(
        fontSize: 36,
        height: 42 / 36,
        letterSpacing: -0.75,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
      displayMedium: GoogleFonts.bricolageGrotesque(
        fontSize: 32,
        height: 38 / 32,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
      headlineLarge: GoogleFonts.bricolageGrotesque(
        fontSize: 28,
        height: 34 / 28,
        letterSpacing: -0.5,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
      headlineMedium: GoogleFonts.bricolageGrotesque(
        fontSize: 22,
        height: 28 / 22,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      titleMedium: GoogleFonts.plusJakartaSans(
        fontSize: 16,
        height: 22 / 16,
        letterSpacing: -0.1,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      bodyMedium: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        height: 21 / 14,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      bodySmall: GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w500,
        color: AppColors.ink,
      ),
      labelLarge: GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      labelMedium: GoogleFonts.plusJakartaSans(
        fontSize: 12,
        height: 16 / 12,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w600,
        color: AppColors.ink,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primarySoft,
        onPrimaryContainer: AppColors.ink,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondarySoft,
        onSecondaryContainer: AppColors.ink,
        tertiary: AppColors.tertiary,
        onTertiary: AppColors.onTertiary,
        tertiaryContainer: AppColors.tertiarySoft,
        onTertiaryContainer: AppColors.ink,
        error: AppColors.danger,
        onError: AppColors.onDanger,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceSecondary,
        outline: AppColors.line,
        outlineVariant: AppColors.line,
        inverseSurface: AppColors.inverse,
        onInverseSurface: AppColors.onInverse,
        inversePrimary: AppColors.primarySoft,
        shadow: AppColors.ink,
        surfaceTint: AppColors.primary,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.large,
          vertical: AppSpacing.medium,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.inkSecondary,
        ),
        border: _inputBorder(AppColors.ink),
        enabledBorder: _inputBorder(AppColors.ink),
        focusedBorder: _inputBorder(AppColors.primary),
        errorBorder: _inputBorder(AppColors.danger),
        focusedErrorBorder: _inputBorder(AppColors.danger),
        errorStyle: textTheme.bodySmall?.copyWith(color: AppColors.danger),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.medium),
      borderSide: BorderSide(color: color, width: 2),
    );
  }
}

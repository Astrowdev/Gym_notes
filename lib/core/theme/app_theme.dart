import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class AppColors {
  static const Color background = Color(0xFF131313);
  static const Color surface = Color(0xFF131313);
  static const Color surfaceBright = Color(0xFF1C1B1B);
  static const Color accent = Color(0xFF2E5BFF);
  static const Color accentGlow = Color(0x332E5BFF);
  static const Color primaryContainer = Color(0xFF2E5BFF);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textOnPrimary = Color(0xFFEFEFFF);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color outline = Color(0xFF2A2A2A);
  static const Color outlineVariant = Color(0xFF434656);
  static const Color surfaceContainerLow = Color(0xFF1C1B1B);
  static const Color error = Color(0xFFFFB4AB);
}

abstract final class AppSpacing {
  static const double xs = 8.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double containerPadding = 16.0;
}

abstract final class AppRadii {
  static const double standard = 8.0;
  static const double pill = 9999.0;
}

abstract final class AppTextStyles {
  static final TextStyle headlineLg = GoogleFonts.hankenGrotesk(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
    color: AppColors.textPrimary,
  );
  static final TextStyle headlineMd = GoogleFonts.hankenGrotesk(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28 / 20,
    color: AppColors.textPrimary,
  );
  static final TextStyle bodyLg = GoogleFonts.hankenGrotesk(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
    color: AppColors.textPrimary,
  );
  static final TextStyle bodySm = GoogleFonts.hankenGrotesk(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.textSecondary,
  );
  static final TextStyle labelCaps = GoogleFonts.jetBrainsMono(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 16 / 11,
    letterSpacing: 11 * 0.1, // 0.1em
    color: AppColors.textSecondary,
  );
  static final TextStyle monoData = GoogleFonts.jetBrainsMono(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
    color: AppColors.textPrimary,
  );
  static final TextStyle labelSmall = GoogleFonts.jetBrainsMono(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 14 / 10,
    letterSpacing: 10 * 0.05, // 0.05em
    color: AppColors.textSecondary,
  );
}

class AppTheme {
  static ThemeData get dark => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme.dark(
          surface: AppColors.surface,
          primary: AppColors.accent,
          onPrimary: AppColors.textPrimary,
          secondary: AppColors.accent,
        ),
        useMaterial3: true,
        fontFamily: GoogleFonts.hankenGrotesk().fontFamily,
        splashFactory: InkRipple.splashFactory,
      );
}

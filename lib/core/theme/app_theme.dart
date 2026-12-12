import 'package:mercusys_manager/core/ui.dart';

/// Base colours for the app. The palette is warm paper in light mode and
/// deep green-black in dark mode, with a single signal-green accent.
abstract final class AppColors {
  static const seed = Color(0xFF0B6B57);

  static const lightBackground = Color(0xFFF2EFE6);
  static const lightSurface = Color(0xFFFCFAF4);

  static const darkBackground = Color(0xFF0A1210);
  static const darkSurface = Color(0xFF101B17);
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = _scheme(brightness);
    final base = (isDark ? Typography.material2021().white : Typography.material2021().black)
        .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

    final textTheme = base.copyWith(
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.15,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: base.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      bodyLarge: base.bodyLarge?.copyWith(height: 1.4),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.4),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
    );

    final fieldFill = isDark ? const Color(0xFF16241F) : const Color(0xFFF1EDE3);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.lightBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fieldFill,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: textTheme.labelLarge,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFFE6F0EA) : const Color(0xFF17231F),
        contentTextStyle: TextStyle(
          color: isDark ? const Color(0xFF0A1210) : Colors.white,
          fontSize: 14,
          height: 1.35,
        ),
        actionTextColor: scheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor:
            isDark ? AppColors.darkSurface : AppColors.lightSurface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 23,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          );
        }),
      ),
      platform: TargetPlatform.android,
    );
  }

  static ColorScheme _scheme(Brightness brightness) {
    final seeded =
        ColorScheme.fromSeed(seedColor: AppColors.seed, brightness: brightness);

    if (brightness == Brightness.light) {
      return seeded.copyWith(
        primary: const Color(0xFF0B6B57),
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFCDEEE2),
        onPrimaryContainer: const Color(0xFF00251C),
        secondary: const Color(0xFF4F635B),
        onSecondary: Colors.white,
        secondaryContainer: const Color(0xFFD7E8DF),
        onSecondaryContainer: const Color(0xFF0C1F18),
        surface: AppColors.lightSurface,
        onSurface: const Color(0xFF17231F),
        onSurfaceVariant: const Color(0xFF52615A),
        outline: const Color(0xFF75847C),
        outlineVariant: const Color(0xFFD9D4C7),
        error: const Color(0xFFA33A32),
        onError: Colors.white,
        errorContainer: const Color(0xFFFBDAD5),
        onErrorContainer: const Color(0xFF3F0704),
        surfaceTint: Colors.transparent,
      );
    }

    return seeded.copyWith(
      primary: const Color(0xFF74D8B9),
      onPrimary: const Color(0xFF00382B),
      primaryContainer: const Color(0xFF124F40),
      onPrimaryContainer: const Color(0xFFC8F5E5),
      secondary: const Color(0xFFA8C0B6),
      onSecondary: const Color(0xFF13251F),
      secondaryContainer: const Color(0xFF263D35),
      onSecondaryContainer: const Color(0xFFD5E9E0),
      surface: AppColors.darkSurface,
      onSurface: const Color(0xFFE6F0EA),
      onSurfaceVariant: const Color(0xFF9DAFA6),
      outline: const Color(0xFF6E8077),
      outlineVariant: const Color(0xFF26362F),
      error: const Color(0xFFFFB4AB),
      onError: const Color(0xFF690005),
      errorContainer: const Color(0xFF5F1410),
      onErrorContainer: const Color(0xFFFFDAD5),
      surfaceTint: Colors.transparent,
    );
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get texts => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get hairline => colors.outlineVariant;

  Color get muted => colors.onSurfaceVariant;

  /// Tabular figures keep changing numbers from shifting their neighbours.
  TextStyle tabular(TextStyle base, {Color? color, FontWeight? fontWeight}) {
    return base.copyWith(
      color: color,
      fontWeight: fontWeight,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  TextStyle mono(TextStyle base, {Color? color, FontWeight? fontWeight}) {
    return base.copyWith(
      color: color,
      fontWeight: fontWeight,
      fontFamily: 'monospace',
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

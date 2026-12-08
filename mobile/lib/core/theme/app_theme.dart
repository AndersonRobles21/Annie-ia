import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/annie_catalog.dart';
import '../data/annie_providers.dart';

/// Tokens de marca de ANNIE.
abstract final class AppColors {
  static const seed = Color(0xFF6B3FA0);
  static const hero = Color(0xFF43265F);
  static const warmBackground = Color(0xFFFBF7F4);
  static const ink = Color(0xFF29252D);
  static const lavender = Color(0xFFEDE5F5);
  static const blush = Color(0xFFF9E4EC);
  static const peach = Color(0xFFFCE9DC);
  static const rose = Color(0xFFD9578A);
}

/// Degradados de marca: dan calidez a cabeceras, tarjetas destacadas y
/// botones principales.
abstract final class AppGradients {
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6B3FA0), Color(0xFF8E4596), Color(0xFFC2416B)],
  );

  static const heroDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B2156), Color(0xFF5A2A5E), Color(0xFF7A2D52)],
  );

  static LinearGradient heroFor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? heroDark : hero;

  /// Fondo suave para tarjetas destacadas (lavanda → rosa → durazno).
  static LinearGradient soft(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: dark
          ? const [Color(0xFF2A2133), Color(0xFF2E1F2A)]
          : const [AppColors.lavender, AppColors.blush, AppColors.peach],
    );
  }
}

/// Sombras suaves teñidas de morado en lugar de bordes grises.
abstract final class AppShadows {
  static List<BoxShadow> soft(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: dark
            ? Colors.black.withValues(alpha: 0.35)
            : AppColors.hero.withValues(alpha: 0.08),
        blurRadius: 18,
        offset: const Offset(0, 6),
      ),
    ];
  }

  static List<BoxShadow> glow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.32),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
}

/// Medidas compartidas para mantener una apariencia consistente.
abstract final class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const regular = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;
}

abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

class AnnieColors extends ThemeExtension<AnnieColors> {
  const AnnieColors({
    required this.hero,
    required this.onHero,
    required this.favorite,
    required this.rating,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.categoryTops,
    required this.categoryBottoms,
    required this.categoryDresses,
    required this.categoryOuterwear,
    required this.categoryShoes,
    required this.categoryAccessories,
  });

  final Color hero;
  final Color onHero;
  final Color favorite;
  final Color rating;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color categoryTops;
  final Color categoryBottoms;
  final Color categoryDresses;
  final Color categoryOuterwear;
  final Color categoryShoes;
  final Color categoryAccessories;

  Color category(GarmentCategory category) => switch (category) {
    GarmentCategory.tops => categoryTops,
    GarmentCategory.bottoms => categoryBottoms,
    GarmentCategory.dresses => categoryDresses,
    GarmentCategory.outerwear => categoryOuterwear,
    GarmentCategory.shoes => categoryShoes,
    GarmentCategory.accessories => categoryAccessories,
  };

  @override
  AnnieColors copyWith({
    Color? hero,
    Color? onHero,
    Color? favorite,
    Color? rating,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? categoryTops,
    Color? categoryBottoms,
    Color? categoryDresses,
    Color? categoryOuterwear,
    Color? categoryShoes,
    Color? categoryAccessories,
  }) {
    return AnnieColors(
      hero: hero ?? this.hero,
      onHero: onHero ?? this.onHero,
      favorite: favorite ?? this.favorite,
      rating: rating ?? this.rating,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      categoryTops: categoryTops ?? this.categoryTops,
      categoryBottoms: categoryBottoms ?? this.categoryBottoms,
      categoryDresses: categoryDresses ?? this.categoryDresses,
      categoryOuterwear: categoryOuterwear ?? this.categoryOuterwear,
      categoryShoes: categoryShoes ?? this.categoryShoes,
      categoryAccessories: categoryAccessories ?? this.categoryAccessories,
    );
  }

  @override
  AnnieColors lerp(ThemeExtension<AnnieColors>? other, double t) {
    if (other is! AnnieColors) return this;
    return AnnieColors(
      hero: Color.lerp(hero, other.hero, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      favorite: Color.lerp(favorite, other.favorite, t)!,
      rating: Color.lerp(rating, other.rating, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      categoryTops: Color.lerp(categoryTops, other.categoryTops, t)!,
      categoryBottoms: Color.lerp(categoryBottoms, other.categoryBottoms, t)!,
      categoryDresses: Color.lerp(categoryDresses, other.categoryDresses, t)!,
      categoryOuterwear: Color.lerp(
        categoryOuterwear,
        other.categoryOuterwear,
        t,
      )!,
      categoryShoes: Color.lerp(categoryShoes, other.categoryShoes, t)!,
      categoryAccessories: Color.lerp(
        categoryAccessories,
        other.categoryAccessories,
        t,
      )!,
    );
  }
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.seed,
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFFC7A8EE) : AppColors.seed,
          onPrimary: dark ? const Color(0xFF2A1640) : Colors.white,
          primaryContainer: dark ? AppColors.hero : AppColors.lavender,
          onPrimaryContainer: dark ? AppColors.lavender : AppColors.hero,
          surface: dark ? const Color(0xFF141117) : AppColors.warmBackground,
          onSurface: dark ? const Color(0xFFF0EBF3) : AppColors.ink,
          onSurfaceVariant: dark
              ? const Color(0xFFB8AFBF)
              : const Color(0xFF6B6570),
          outline: dark ? const Color(0xFF8D8494) : const Color(0xFF8F8895),
          outlineVariant: dark
              ? const Color(0xFF342D3A)
              : const Color(0xFFEBE4E0),
          error: dark ? const Color(0xFFF2A49E) : const Color(0xFFB3261E),
          errorContainer: dark
              ? const Color(0xFF4A1F1C)
              : const Color(0xFFFBE4E2),
          surfaceContainerLowest: dark ? const Color(0xFF1D1921) : Colors.white,
          surfaceContainerLow: dark ? const Color(0xFF1D1921) : Colors.white,
          // Contenedores en la misma temperatura cálida que el fondo crema.
          surfaceContainer: dark
              ? const Color(0xFF252029)
              : const Color(0xFFF4EEEA),
          surfaceContainerHigh: dark
              ? const Color(0xFF2F2934)
              : const Color(0xFFECE4DF),
        );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Roboto',
      extensions: [
        AnnieColors(
          hero: dark ? const Color(0xFF2C1A3F) : AppColors.hero,
          onHero: dark ? const Color(0xFFF4EEF9) : Colors.white,
          favorite: dark ? const Color(0xFFF08AA8) : const Color(0xFFC2416B),
          rating: dark ? const Color(0xFFF0BE52) : const Color(0xFFD49A1F),
          success: dark ? const Color(0xFF7FCBA4) : const Color(0xFF2E7D5B),
          successContainer: dark
              ? const Color(0xFF1E3A2D)
              : const Color(0xFFE3F2EA),
          warning: dark ? const Color(0xFFF0C06A) : const Color(0xFF9A6A12),
          warningContainer: dark
              ? const Color(0xFF3A2E17)
              : const Color(0xFFFBF0D9),
          categoryTops: dark
              ? const Color(0xFFC3A4EC)
              : const Color(0xFF7B52B3),
          categoryBottoms: dark
              ? const Color(0xFF8EC1E2)
              : const Color(0xFF366C8F),
          categoryDresses: dark
              ? const Color(0xFFEDA58C)
              : const Color(0xFFB0563A),
          categoryOuterwear: dark
              ? const Color(0xFFDDB77E)
              : const Color(0xFF8A6532),
          categoryShoes: dark
              ? const Color(0xFFA8C9A2)
              : const Color(0xFF4E6B4A),
          categoryAccessories: dark
              ? const Color(0xFFF0A0BE)
              : const Color(0xFFA8436A),
        ),
      ],
    );

    return base.copyWith(
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: base.textTheme.copyWith(
        displaySmall: base.textTheme.displaySmall?.copyWith(
          fontFamily: 'serif',
          fontSize: 34,
          fontWeight: FontWeight.w600,
          height: 1.2,
          letterSpacing: -0.3,
        ),
        headlineMedium: base.textTheme.headlineMedium?.copyWith(
          fontFamily: 'serif',
          fontSize: 28,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        titleSmall: base.textTheme.titleSmall?.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          fontSize: 15,
          height: 1.45,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          height: 1.45,
        ),
        labelSmall: base.textTheme.labelSmall?.copyWith(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.72,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: dark ? 0 : 3,
        shadowColor: AppColors.hero.withValues(alpha: 0.18),
        surfaceTintColor: Colors.transparent,
        color: colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: BorderSide(
            color: dark ? colorScheme.outlineVariant : Colors.transparent,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: WidgetStatePropertyAll(
            BorderSide(color: colorScheme.outlineVariant),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colorScheme.primary
                : colorScheme.surfaceContainerLowest,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? colorScheme.onPrimary
                : colorScheme.onSurface,
          ),
          textStyle: WidgetStatePropertyAll(
            base.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: colorScheme.outlineVariant),
        backgroundColor: colorScheme.surfaceContainerLowest,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: base.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        iconColor: colorScheme.primary,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 4,
        highlightElevation: 6,
        extendedTextStyle: base.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
        shape: const StadiumBorder(),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: dark
            ? colorScheme.surfaceContainerHigh
            : AppColors.hero,
        contentTextStyle: base.textTheme.bodyMedium?.copyWith(
          color: dark ? colorScheme.onSurface : Colors.white,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xxl),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xxl),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colorScheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.4)),
          textStyle: base.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.regular,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: base.textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
          fontFamily: 'serif',
          fontSize: 19,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ref.read(initialThemeModeProvider);

  /// Cambia el tema y lo guarda. Un fallo al guardar no bloquea el cambio
  /// visual: solo se perdería la preferencia al reiniciar.
  void set(ThemeMode mode) {
    state = mode;
    ref
        .read(annieRepositoryProvider)
        .setSetting(themeModeSettingKey, mode.name)
        .ignore();
  }
}

// Flutter Brand Theme (Light + Dark)
// Palette provided by user:
// ["#004b23","#006400","#007200","#008000","#38b000","#70e000","#9ef01a","#ccff33"]
// Apply radius 16 where applicable. Material 3 enabled.
// Drop this file into your project and import `brand_theme.dart`.
// Then use: theme: BrandTheme.light, darkTheme: BrandTheme.dark, themeMode: ThemeMode.system

import 'package:flutter/material.dart';

class BrandTheme {
  // Core palette
  static const Color d1 = Color(0xFF004B23); // darkest
  static const Color d2 = Color(0xFF006400);
  static const Color d3 = Color(0xFF007200);
  static const Color d4 = Color(0xFF008000);
  static const Color l1 = Color(0xFF38B000);
  static const Color l2 = Color(0xFF70E000);
  static const Color l3 = Color(0xFF9EF01A);
  static const Color l4 = Color(0xFFCCFF33); // lightest / fluorescent

  static const double _radius = 16;

  static const BorderRadius kRadius = BorderRadius.all(
    Radius.circular(_radius),
  );
  static final kRoundedShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(_radius),
  );

  // Subtle neutrals derived from the palette (kept slightly warm for readability)
  static const Color _lightBackground = Color(0xFFF7FAF3);
  static const Color _lightSurface = Colors.white;
  static const Color _darkBackground = Color(0xFF0E130E);
  static const Color _darkSurface = Color(0xFF141A14);

  // ColorSchemes tuned for contrast + pop
  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: l1, // main brand green
    onPrimary: Colors.white,
    primaryContainer: l3, // juicy container / emphasis
    onPrimaryContainer: d1,
    secondary: d3, // deeper green for accents
    onSecondary: Colors.white,
    secondaryContainer: l2,
    onSecondaryContainer: d1,
    tertiary: d2, // for chips/sliders
    onTertiary: Colors.white,
    tertiaryContainer: l4,
    onTertiaryContainer: d1,
    error: Color(0xFFBA1A1A),
    onError: Colors.white,
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF410002),
    surface: _lightSurface,
    onSurface: Color(0xFF111511),
    surfaceContainerHighest: Color(0xFFE3E8DE),
    onSurfaceVariant: Color(0xFF434B41),
    outline: Color(0xFF75806F),
    outlineVariant: Color(0xFFC8CFBF),
    scrim: Colors.black,
    shadow: Colors.black,
    inverseSurface: Color(0xFF232A23),
    onInverseSurface: Colors.white,
    inversePrimary: d4,
    surfaceTint: l1,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: l3, // brighter in dark for pop
    onPrimary: Color(0xFF14250A),
    primaryContainer: d3,
    onPrimaryContainer: Colors.white,
    secondary: l2,
    onSecondary: Color(0xFF10220A),
    secondaryContainer: d2,
    onSecondaryContainer: Colors.white,
    tertiary: l1,
    onTertiary: Color(0xFF0E1F08),
    tertiaryContainer: d1,
    onTertiaryContainer: Colors.white,
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: _darkSurface,
    onSurface: Color(0xFFE6EDE3),
    surfaceContainerHighest: Color(0xFF394137),
    onSurfaceVariant: Color(0xFFC8CFBF),
    outline: Color(0xFF8F9988),
    outlineVariant: Color(0xFF2C332B),
    scrim: Colors.black,
    shadow: Colors.black,
    inverseSurface: Color(0xFFE7ECE5),
    onInverseSurface: Color(0xFF111511),
    inversePrimary: l1,
    surfaceTint: l3,
  );

  // A small extension so you can access gradients and brand tints
  static BrandColors lightBrand = const BrandColors(
    gradient: [l1, l2, l3],
    subtleGradient: [Colors.white, l4],
    tintedOverlay: Color(0x1A38B000), // 10% alpha tint
  );

  static BrandColors darkBrand = const BrandColors(
    gradient: [l3, l2, l1],
    subtleGradient: [Color(0xFF1A211A), d1],
    tintedOverlay: Color(0x1A9EF01A), // 10% alpha tint
  );

  // Text styles with a fresh, modern feel
  static TextTheme _textTheme(Color onSurface) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 57,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: onSurface,
      ),
      displayMedium: TextStyle(
        fontSize: 45,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: onSurface,
      ),
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      headlineLarge: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5, color: onSurface),
      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.5,
        color: onSurface.withOpacity(0.9),
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.4,
        color: onSurface.withOpacity(0.7),
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: onSurface.withOpacity(0.9),
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: onSurface.withOpacity(0.8),
      ),
    );
  }

  static ThemeData _base(ColorScheme scheme, BrandColors brand) {
    final onSurface = scheme.onSurface;
    const borderSide = BorderSide(width: 1.25);

    final inputBorder = OutlineInputBorder(
      borderRadius: kRadius,
      borderSide: borderSide.copyWith(color: scheme.outline),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: kRadius,
      borderSide: borderSide.copyWith(color: scheme.primary),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: kRadius,
      borderSide: borderSide.copyWith(color: scheme.error),
    );

    // Visual density tuned for desktop & mobile
    const density = VisualDensity(horizontal: -0.5, vertical: -0.5);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: density,
      scaffoldBackgroundColor: scheme.surface,
      canvasColor: scheme.surface,
      textTheme: _textTheme(onSurface),
      applyElevationOverlayColor: true,

      // Global shapes
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 1,
        shape: kRoundedShape,
        margin: const EdgeInsets.all(8),
        clipBehavior: Clip.antiAlias,
      ),

      // Buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(kRoundedShape),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
          elevation: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled) ? 0 : 1,
          ),
          shadowColor: WidgetStateProperty.all(scheme.shadow.withOpacity(0.2)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.surfaceContainerHighest;
            }
            if (states.contains(WidgetState.pressed)) {
              return scheme.primaryContainer;
            }
            return scheme.primary;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return scheme.onSurfaceVariant;
            }
            if (states.contains(WidgetState.pressed)) {
              return scheme.onPrimaryContainer;
            }
            return scheme.onPrimary;
          }),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(kRoundedShape),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(kRoundedShape),
          side: WidgetStateProperty.resolveWith((states) {
            final c = states.contains(WidgetState.pressed)
                ? scheme.primary
                : scheme.outline;
            return BorderSide(color: c, width: 1.25);
          }),
          foregroundColor: WidgetStateProperty.all(scheme.primary),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(kRoundedShape),
          foregroundColor: WidgetStateProperty.all(scheme.primary),
          overlayColor: WidgetStateProperty.all(brand.tintedOverlay),
          padding: WidgetStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStateProperty.all(kRoundedShape),
          padding: WidgetStateProperty.all(const EdgeInsets.all(12)),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.pressed)) {
              return scheme.primaryContainer;
            }
            return Colors.transparent;
          }),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
        ),
        elevation: 3,
      ),

      // Inputs: TextField, Dropdown, etc. (all consistent)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: focusedBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder.copyWith(
          borderSide: errorBorder.borderSide.copyWith(width: 1.5),
        ),
        disabledBorder: inputBorder.copyWith(
          borderSide: inputBorder.borderSide.copyWith(
            color: scheme.outlineVariant,
          ),
        ),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        helperStyle: TextStyle(color: scheme.onSurfaceVariant),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme:
            const InputDecorationTheme(), // inherit from above
        menuStyle: MenuStyle(
          shape: WidgetStateProperty.all(kRoundedShape),
          elevation: WidgetStateProperty.all(3),
          backgroundColor: WidgetStateProperty.all(scheme.surface),
        ),
      ),

      // Selection controls
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        side: BorderSide(width: 1.5, color: scheme.outline),
        checkColor: WidgetStateProperty.all(scheme.onPrimary),
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent,
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.outline,
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(scheme.outlineVariant),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHighest;
        }),
      ),

      // Navigation
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        elevation: 0,
        scrolledUnderElevation: 2,
        surfaceTintColor: scheme.surfaceTint,
        foregroundColor: scheme.onSurface,
        titleTextStyle: _textTheme(onSurface).titleLarge,
        shape: kRoundedShape,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        elevation: 2,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.all(
          _textTheme(onSurface).labelMedium,
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          );
        }),
        height: 72,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: _textTheme(onSurface).labelLarge,
        unselectedLabelTextStyle: _textTheme(onSurface).labelMedium,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.primary,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicator: UnderlineTabIndicator(
          borderSide: BorderSide(color: scheme.primary, width: 2),
          insets: const EdgeInsets.symmetric(horizontal: 24),
        ),
        labelStyle: _textTheme(onSurface).titleMedium,
        unselectedLabelStyle: _textTheme(onSurface).titleMedium,
      ),

      // Feedback & Overlays
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(
          color: scheme.onInverseSurface,
          fontWeight: FontWeight.w600,
        ),
        actionTextColor: scheme.inversePrimary,
        shape: kRoundedShape,
        behavior: SnackBarBehavior.floating,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: kRadius,
        ),
        textStyle: TextStyle(color: scheme.onInverseSurface),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surfaceTint,
        shape: kRoundedShape,
        titleTextStyle: _textTheme(onSurface).titleLarge,
        contentTextStyle: _textTheme(onSurface).bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: scheme.surfaceTint,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(_radius)),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      datePickerTheme: DatePickerThemeData(
        shape: kRoundedShape,
        headerBackgroundColor: scheme.primaryContainer,
        headerForegroundColor: scheme.onPrimaryContainer,
        dayForegroundColor: WidgetStateProperty.all(scheme.onSurface),
        todayForegroundColor: WidgetStateProperty.all(scheme.primary),
        todayBackgroundColor: WidgetStateProperty.all(
          scheme.primary.withOpacity(0.1),
        ),
        rangePickerHeaderForegroundColor: scheme.onPrimaryContainer,
      ),
      timePickerTheme: TimePickerThemeData(
        shape: kRoundedShape,
        backgroundColor: scheme.surface,
        hourMinuteShape: kRoundedShape,
        dialBackgroundColor: scheme.surfaceContainerHighest,
        dialHandColor: scheme.primary,
      ),

      // Surfaces
      bottomAppBarTheme: BottomAppBarThemeData(
        color: scheme.surface,
        elevation: 2,
        shape: const AutomaticNotchedShape(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(_radius)),
          ),
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: scheme.surface,
        shape: kRoundedShape,
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStateProperty.all(scheme.surface),
          shape: WidgetStateProperty.all(kRoundedShape),
          elevation: WidgetStateProperty.all(3),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: kRoundedShape,
        side: BorderSide(color: scheme.outline),
        selectedColor: scheme.primaryContainer,
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: _textTheme(onSurface).labelMedium!,
        backgroundColor: scheme.surface,
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
        smallSize: 18,
        largeSize: 24,
      ),

      // Progress, sliders, etc.
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearMinHeight: 6,
      ),
      sliderTheme: SliderThemeData(
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        trackHeight: 6,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.surfaceContainerHighest,
      ),
      dividerTheme: DividerThemeData(
        thickness: 1,
        color: scheme.outlineVariant,
        space: 24,
      ),
      listTileTheme: ListTileThemeData(
        shape: kRoundedShape,
        tileColor: scheme.surface,
        selectedTileColor: scheme.primary.withOpacity(0.08),
        iconColor: scheme.onSurfaceVariant,
        selectedColor: scheme.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),

      // Text selection & cursor
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withOpacity(0.25),
        selectionHandleColor: scheme.primary,
      ),

      // Extensions
      extensions: <ThemeExtension<dynamic>>[brand],
    );
  }

  static ThemeData get light => _base(_lightScheme, lightBrand);
  static ThemeData get dark => _base(_darkScheme, darkBrand);
}

// Brand extension for quick access to gradients and overlays
class BrandColors extends ThemeExtension<BrandColors> {
  final List<Color> gradient;
  final List<Color> subtleGradient;
  final Color tintedOverlay;

  const BrandColors({
    required this.gradient,
    required this.subtleGradient,
    required this.tintedOverlay,
  });

  @override
  BrandColors copyWith({
    List<Color>? gradient,
    List<Color>? subtleGradient,
    Color? tintedOverlay,
  }) {
    return BrandColors(
      gradient: gradient ?? this.gradient,
      subtleGradient: subtleGradient ?? this.subtleGradient,
      tintedOverlay: tintedOverlay ?? this.tintedOverlay,
    );
  }

  @override
  ThemeExtension<BrandColors> lerp(
    ThemeExtension<BrandColors>? other,
    double t,
  ) {
    if (other is! BrandColors) return this;
    Color lerp(Color a, Color b) => Color.lerp(a, b, t)!;
    return BrandColors(
      gradient: List.generate(
        gradient.length,
        (i) => lerp(gradient[i], other.gradient[i]),
      ),
      subtleGradient: List.generate(
        subtleGradient.length,
        (i) => lerp(subtleGradient[i], other.subtleGradient[i]),
      ),
      tintedOverlay: lerp(tintedOverlay, other.tintedOverlay),
    );
  }
}

// Example usage widgets (optional):
//
// class BrandGradientButton extends StatelessWidget {
//   final VoidCallback onPressed;
//   final Widget child;
//   const BrandGradientButton({super.key, required this.onPressed, required this.child});
//   @override
//   Widget build(BuildContext context) {
//     final brand = Theme.of(context).extension<BrandColors>()!;
//     final scheme = Theme.of(context).colorScheme;
//     return DecoratedBox(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(colors: brand.gradient),
//         borderRadius: BrandTheme.kRadius,
//       ),
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.transparent,
//           shadowColor: Colors.transparent,
//           shape: BrandTheme.kRoundedShape,
//           padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
//         ),
//         onPressed: onPressed,
//         child: DefaultTextStyle.merge(
//           style: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w800),
//           child: child,
//         ),
//       ),
//     );
//   }
// }
//
// In MaterialApp:
// MaterialApp(
//   theme: BrandTheme.light,
//   darkTheme: BrandTheme.dark,
//   themeMode: ThemeMode.system,
//   home: const HomePage(),
// )

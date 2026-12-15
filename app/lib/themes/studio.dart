import 'package:material_ui/material_ui.dart';

const ink = Color(0xff09182c);
const paper = Color(0xfffaf4e8);
const gilt = Color(0xffffd18a);
const bronze = Color(0xff754300);

ThemeData studio(bool dark) {
  final background = dark ? ink : paper;
  final foreground = dark ? const Color(0xfffff4de) : const Color(0xff1a2840);
  final panel = dark ? const Color(0xff122841) : const Color(0xfffffcf4);
  final accent = dark ? gilt : bronze;
  final muted = dark ? const Color(0xffbdd0df) : const Color(0xff43576c);
  final edge = dark ? const Color(0xff48617b) : const Color(0xffb5ada1);
  final seed = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: dark ? Brightness.dark : Brightness.light,
  );
  final colors = seed.copyWith(
    primary: accent,
    onPrimary: dark ? ink : Colors.white,
    primaryContainer: dark ? const Color(0xff503e29) : const Color(0xffffe0aa),
    onPrimaryContainer: foreground,
    secondary: dark ? const Color(0xff83e0d1) : const Color(0xff09645f),
    onSecondaryContainer: foreground,
    secondaryContainer: dark
        ? const Color(0xff134847)
        : const Color(0xffc7ece4),
    surface: background,
    onSurface: foreground,
    surfaceContainer: panel,
    surfaceContainerLow: panel,
    surfaceContainerHigh: panel,
    surfaceContainerHighest: panel,
    onSurfaceVariant: muted,
    outline: dark ? const Color(0xff96afc5) : const Color(0xff696454),
    outlineVariant: edge,
  );
  final base = ThemeData(
    colorScheme: colors,
    scaffoldBackgroundColor: background,
    fontFamily: 'Source Sans',
    fontFamilyFallback: const ['Trigrams'],
    useMaterial3: true,
  );
  TextStyle title(double size) => TextStyle(
    fontFamily: 'Lora',
    fontFamilyFallback: const ['Source Sans', 'Trigrams'],
    fontSize: size,
    height: 1.24,
    color: foreground,
    fontWeight: FontWeight.w500,
    letterSpacing: -.35,
  );
  final text = base.textTheme.copyWith(
    displaySmall: title(40),
    headlineLarge: title(33),
    headlineMedium: title(27),
    headlineSmall: title(23),
    titleLarge: title(20),
    titleMedium: TextStyle(
      fontFamily: 'Source Sans',
      fontFamilyFallback: const ['Trigrams'],
      fontSize: 18,
      height: 1.28,
      fontWeight: FontWeight.w700,
      color: foreground,
    ),
    bodyLarge: base.textTheme.bodyLarge!.copyWith(
      fontSize: 18,
      height: 1.5,
      color: foreground,
    ),
    bodyMedium: base.textTheme.bodyMedium!.copyWith(
      fontSize: 16,
      height: 1.43,
      color: foreground,
    ),
    bodySmall: base.textTheme.bodySmall!.copyWith(
      fontSize: 15,
      height: 1.36,
      color: foreground,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Source Sans',
      fontFamilyFallback: const ['Trigrams'],
      fontSize: 16,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: foreground,
    ),
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(13));
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: colors.outline),
  );
  return base.copyWith(
    textTheme: text,
    appBarTheme: AppBarThemeData(
      backgroundColor: background,
      foregroundColor: foreground,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: background.withValues(alpha: .77),
      labelStyle: text.bodyMedium!.copyWith(color: muted),
      hintStyle: TextStyle(color: muted),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: BorderSide(color: accent, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
      errorMaxLines: 4,
    ),
    dividerColor: edge,
    iconTheme: IconThemeData(color: accent),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 50),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: text.labelLarge,
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        textStyle: text.labelLarge,
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: text.labelLarge,
        shape: shape,
      ),
    ),
    chipTheme: ChipThemeData(
      labelStyle: text.bodyMedium,
      backgroundColor: panel,
      selectedColor: colors.secondaryContainer,
    ),
    tooltipTheme: const TooltipThemeData(
      waitDuration: Duration(milliseconds: 450),
    ),
    expansionTileTheme: ExpansionTileThemeData(
      textColor: accent,
      iconColor: accent,
      collapsedIconColor: muted,
      shape: const Border(),
      collapsedShape: const Border(),
    ),
  );
}

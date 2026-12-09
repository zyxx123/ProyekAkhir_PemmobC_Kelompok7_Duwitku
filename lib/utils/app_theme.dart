import 'package:flutter/material.dart';

/// Palet "Fintech Green & Lime — Liquid Glass" (lihat docs/03 bagian 1).
abstract final class AppColors {
  // Warna merek (sama di terang & gelap)
  static const forest = Color(0xFF083328); // hijau hutan gelap
  static const forestLight = Color(0xFF0A3D30);
  static const forestDeep = Color(0xFF06281F);
  static const lime = Color(0xFFA3F03A);
  static const limeLight = Color(0xFFB6FF4D);
  static const emerald = Color(0xFF34D399);

  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: forest, // aksen teks/tombol terpilih
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFEBF7F2), // mint lembut
    onPrimaryContainer: forest,
    secondary: lime,
    onSecondary: forest,
    secondaryContainer: Color(0xFFEBF7F2),
    onSecondaryContainer: forest,
    tertiary: Color(0xFFF59E0B),
    onTertiary: Colors.white,
    error: Color(0xFFEF4444),
    onError: Colors.white,
    surface: Color(0xFFF4F7F5),
    onSurface: Color(0xFF0F172A),
    surfaceContainerLowest: Colors.white,
    surfaceContainerHighest: Color(0xFFF1F5F3),
    onSurfaceVariant: Color(0xFF64748B),
    outline: Color(0xFF94A3B8),
    outlineVariant: Color(0x0D083328),
  );

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: lime,
    onPrimary: forest,
    primaryContainer: Color(0xFF14382E),
    onPrimaryContainer: lime,
    secondary: lime,
    onSecondary: forest,
    secondaryContainer: Color(0xFF14382E),
    onSecondaryContainer: lime,
    tertiary: Color(0xFFFBBF24),
    onTertiary: forest,
    error: Color(0xFFF87171),
    onError: forest,
    surface: Color(0xFF061511),
    onSurface: Color(0xFFF8FAFC),
    surfaceContainerLowest: Color(0xFF0E231D),
    surfaceContainerHighest: Color(0xFF142F28),
    onSurfaceVariant: Color(0xFF94A3B8),
    outline: Color(0xFF64748B),
    outlineVariant: Color(0x0FFFFFFF),
  );
}

/// Warna tambahan di luar ColorScheme: pemasukan/pengeluaran dan permukaan "bubble".
@immutable
class ExtendedColors extends ThemeExtension<ExtendedColors> {
  const ExtendedColors({
    required this.income,
    required this.expense,
    required this.bubbleCard,
    required this.bubbleItem,
    required this.bubbleBorder,
    required this.shadow,
  });

  final Color income;
  final Color expense;
  final Color bubbleCard; // latar kartu besar
  final Color bubbleItem; // latar baris/field
  final Color bubbleBorder;
  final Color shadow;

  static const light = ExtendedColors(
    income: Color(0xFF10B981),
    expense: Color(0xFFEF4444),
    bubbleCard: Color(0xE0FFFFFF),
    bubbleItem: Color(0xA6F1F5F3),
    bubbleBorder: Color(0xB3FFFFFF),
    shadow: Color(0x0F083328),
  );

  static const dark = ExtendedColors(
    income: Color(0xFF34D399),
    expense: Color(0xFFF87171),
    bubbleCard: Color(0xC70E231D),
    bubbleItem: Color(0x8C142F28),
    bubbleBorder: Color(0x14FFFFFF),
    shadow: Color(0x80000000),
  );

  static ExtendedColors of(BuildContext context) => Theme.of(context).extension<ExtendedColors>() ?? light;

  @override
  ExtendedColors copyWith({
    Color? income,
    Color? expense,
    Color? bubbleCard,
    Color? bubbleItem,
    Color? bubbleBorder,
    Color? shadow,
  }) =>
      ExtendedColors(
        income: income ?? this.income,
        expense: expense ?? this.expense,
        bubbleCard: bubbleCard ?? this.bubbleCard,
        bubbleItem: bubbleItem ?? this.bubbleItem,
        bubbleBorder: bubbleBorder ?? this.bubbleBorder,
        shadow: shadow ?? this.shadow,
      );

  @override
  ExtendedColors lerp(ExtendedColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t) ?? a;
    return ExtendedColors(
      income: mix(income, other.income),
      expense: mix(expense, other.expense),
      bubbleCard: mix(bubbleCard, other.bubbleCard),
      bubbleItem: mix(bubbleItem, other.bubbleItem),
      bubbleBorder: mix(bubbleBorder, other.bubbleBorder),
      shadow: mix(shadow, other.shadow),
    );
  }
}

/// Ukuran spasi standar.
abstract final class Spacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

/// Radius sudut dan ukuran komponen yang dipakai berulang.
abstract final class AppShapes {
  static const field = 16.0; // input
  static const iconBox = 18.0; // kotak ikon transaksi
  static const item = 22.0; // baris "bubble item"
  static const smallCard = 26.0;
  static const card = 32.0; // "bubble card"
  static const sheet = 44.0; // lembar melengkung di bawah header Beranda
  static const iconCircle = 44.0;
  static const minTouchTarget = 48.0;
  static const progressHeight = 10.0;
  static const navBarHeight = 68.0;

  /// Ruang kosong di bawah konten agar tidak tertutup bottom nav melayang.
  static const navClearance = 112.0;
}

abstract final class AppTheme {
  static const fontFamily = 'SpaceGrotesk';

  static ThemeData light() => _build(AppColors.lightScheme, ExtendedColors.light);

  static ThemeData dark() => _build(AppColors.darkScheme, ExtendedColors.dark);

  static ThemeData _build(ColorScheme scheme, ExtendedColors extended) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: fontFamily);
    final text = base.textTheme;
    final fieldRadius = BorderRadius.circular(AppShapes.field);
    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      extensions: [extended],
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(fontSize: 34, fontWeight: FontWeight.w700, letterSpacing: -0.8),
        headlineSmall: text.headlineSmall?.copyWith(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5),
        titleLarge: text.titleLarge?.copyWith(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4),
        titleMedium: text.titleMedium?.copyWith(fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: -0.2),
        titleSmall: text.titleSmall?.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
        bodyLarge: text.bodyLarge?.copyWith(fontSize: 15),
        bodyMedium: text.bodyMedium?.copyWith(fontSize: 13),
        labelLarge: text.labelLarge?.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
        labelMedium: text.labelMedium?.copyWith(fontSize: 12, fontWeight: FontWeight.w700),
        labelSmall: text.labelSmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w500),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: extended.bubbleItem,
        contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.md, vertical: 14),
        border: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.outlineVariant)),
        enabledBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.outlineVariant)),
        focusedBorder: OutlineInputBorder(
          borderRadius: fieldRadius,
          borderSide: BorderSide(color: AppColors.lime.withValues(alpha: 0.6), width: 2),
        ),
        errorBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.error)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: fieldRadius, borderSide: BorderSide(color: scheme.error, width: 2)),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w500),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.card)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.card)),
        headerBackgroundColor: AppColors.forest,
        headerForegroundColor: Colors.white,
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.forest : null,
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? AppColors.lime : null,
        ),
        todayBorder: const BorderSide(color: AppColors.lime, width: 1.5),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.forest,
        contentTextStyle: const TextStyle(fontFamily: fontFamily, color: Colors.white, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppShapes.item)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: const TextStyle(fontFamily: fontFamily, fontWeight: FontWeight.w700),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}

import 'package:material_ui/material_ui.dart';

/// Token desain v2 (diterjemahkan langsung dari design-v2/tokens.css).
abstract final class K {
  static const primary = Color(0xFF0F8A86);
  static const primaryDark = Color(0xFF0B6B68);
  static const primarySoft = Color(0xFFE4F4F3);
  static const blue = Color(0xFF2563EB);
  static const blueSoft = Color(0xFFE6EEFD);

  static const bg = Color(0xFFF2F5F9);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF6F8FB);
  static const text = Color(0xFF0F1B2D);
  static const text2 = Color(0xFF56657A);
  static const text3 = Color(0xFF8B97A8);
  static const border = Color(0xFFE6EBF1);

  static const catNormal = Color(0xFF1E7D34), catNormalBg = Color(0xFFE3F5E6);
  static const catMeningkat = Color(0xFF8A6A00), catMeningkatBg = Color(0xFFFFF3BF);
  static const catTahap1 = Color(0xFFC2410C), catTahap1Bg = Color(0xFFFFE7D6);
  static const catTahap2 = Color(0xFFC0262D), catTahap2Bg = Color(0xFFFDE3E3);
  static const dotNormal = Color(0xFF34B254);
  static const dotMeningkat = Color(0xFFF5C518);
  static const dotTahap1 = Color(0xFFFB8C2E);
  static const dotTahap2 = Color(0xFFEF4444);

  static const tensi = Color(0xFFE5484D), tensiBg = Color(0xFFFDECEC);
  static const gula = Color(0xFF7C5CE0), gulaBg = Color(0xFFEEEAFB);
  static const error = Color(0xFFD32F2F), errorBg = Color(0xFFFDECEC);

  static const chartSis = Color(0xFF0E9489);
  static const chartDia = Color(0xFF7C5CE0);

  static const font = 'PlusJakartaSans';

  static const rMd = 14.0, rLg = 20.0, rXl = 26.0;

  /// --header-grad: linear-gradient(135deg, #0C9389 0%, #0E86A8 48%, #2563EB 100%)
  static const headerGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0C9389), Color(0xFF0E86A8), Color(0xFF2563EB)],
    stops: [0, 0.48, 1],
  );

  /// .btn-primary / .a-tensi
  static const btnGrad = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0E9489), Color(0xFF1D6FD6)],
  );

  static const shadowCard = [
    BoxShadow(color: Color(0x0A0F1B2D), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0F0F1B2D), offset: Offset(0, 8), blurRadius: 20),
  ];
  static const shadowFloat = [
    BoxShadow(color: Color(0x240F2850), offset: Offset(0, 12), blurRadius: 28),
  ];
  static const shadowBtn = [
    BoxShadow(color: Color(0x47146EAA), offset: Offset(0, 8), blurRadius: 18),
  ];
}

/// Gaya teks dasar: Plus Jakarta Sans, letter-spacing -0.1 seperti body di CSS.
TextStyle ts(double size, FontWeight w, {Color color = K.text, double ls = -0.1, double? height}) => TextStyle(
      fontFamily: K.font,
      fontSize: size,
      fontWeight: w,
      color: color,
      letterSpacing: ls,
      // 1.26 = line-height "normal" Plus Jakarta Sans (ascent 1038 + descent 222) seperti di browser.
      height: height ?? 1.26,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

const w500 = FontWeight.w500, w600 = FontWeight.w600, w700 = FontWeight.w700, w800 = FontWeight.w800;

ThemeData buatTema() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: K.font,
    scaffoldBackgroundColor: K.bg,
    colorScheme: ColorScheme.fromSeed(seedColor: K.primary, primary: K.primary, surface: K.surface),
    splashFactory: InkRipple.splashFactory,
  );
  return base.copyWith(
    textSelectionTheme: const TextSelectionThemeData(cursorColor: K.primary, selectionHandleColor: K.primary),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: K.text,
      contentTextStyle: ts(13.5, w600, color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

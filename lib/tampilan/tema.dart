import 'package:flutter/material.dart';

/// Warna aplikasi. Siang dan malam memakai pemandangan yang sama.
@immutable
class Warna extends ThemeExtension<Warna> {
  const Warna({
    required this.malam,
    required this.langitAtas,
    required this.langitBawah,
    required this.awan,
    required this.gunungJauh,
    required this.gunungDekat,
    required this.lautAtas,
    required this.lautTengah,
    required this.laut,
    required this.lautDalam,
    required this.diLangit,
    required this.diLaut,
    required this.diLautRedup,
    required this.kertas,
    required this.kertasRedup,
    required this.garis,
    required this.tinta,
    required this.tintaRedup,
    required this.merah,
    required this.merahTua,
    required this.matahari,
    required this.hijau,
  });

  final bool malam;
  final Color langitAtas, langitBawah, awan, gunungJauh, gunungDekat;
  final Color lautAtas, lautTengah, laut, lautDalam;

  /// Teks di atas langit dan di atas laut.
  final Color diLangit, diLaut, diLautRedup;

  final Color kertas, kertasRedup, garis, tinta, tintaRedup;
  final Color merah, merahTua, matahari, hijau;

  static const siang = Warna(
    malam: false,
    langitAtas: Color(0xFF8FD0DC),
    langitBawah: Color(0xFFE2F3EC),
    awan: Color(0xFFFFFFFF),
    gunungJauh: Color(0xFF7DB8B8),
    gunungDekat: Color(0xFF3F8F7C),
    lautAtas: Color(0xFF3FA3A8),
    lautTengah: Color(0xFF1F7E88),
    laut: Color(0xFF125F6B),
    lautDalam: Color(0xFF0D4A55),
    diLangit: Color(0xFF0E3440),
    diLaut: Color(0xFFFFFFFF),
    diLautRedup: Color(0xFFCBE6E6),
    kertas: Color(0xFFFFFFFF),
    kertasRedup: Color(0xFFEAF3F2),
    garis: Color(0xFFD3E1E0),
    tinta: Color(0xFF12303A),
    tintaRedup: Color(0xFF4B666E),
    merah: Color(0xFFCB2A34),
    merahTua: Color(0xFF9E1D27),
    matahari: Color(0xFFFFBE3D),
    hijau: Color(0xFF16744F),
  );

  static const gelap = Warna(
    malam: true,
    langitAtas: Color(0xFF0B1A33),
    langitBawah: Color(0xFF2B4A66),
    awan: Color(0xFF3A5775),
    gunungJauh: Color(0xFF23405A),
    gunungDekat: Color(0xFF15303F),
    lautAtas: Color(0xFF1D4C5C),
    lautTengah: Color(0xFF133B49),
    laut: Color(0xFF0C2A36),
    lautDalam: Color(0xFF081E28),
    diLangit: Color(0xFFF0F6F6),
    diLaut: Color(0xFFF0F6F6),
    diLautRedup: Color(0xFFA9C4C9),
    kertas: Color(0xFF1B3D4A),
    kertasRedup: Color(0xFF264B59),
    garis: Color(0xFF35596A),
    tinta: Color(0xFFF0F6F6),
    tintaRedup: Color(0xFFB0C8CD),
    merah: Color(0xFFFF8C86),
    merahTua: Color(0xFFB9313A),
    matahari: Color(0xFFFFD27A),
    hijau: Color(0xFF7FDDB2),
  );

  @override
  Warna copyWith() => this;

  @override
  Warna lerp(Warna? lain, double t) => t < .5 ? this : (lain ?? this);
}

extension KonteksWarna on BuildContext {
  Warna get warna => Theme.of(this).extension<Warna>()!;
  bool get tanpaGerak => MediaQuery.disableAnimationsOf(this);
}

const slab = TextStyle(fontFamily: 'Slab', fontWeight: FontWeight.w400, height: 1.1);

ThemeData buatTema(Warna w) {
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.siang.laut,
    brightness: w.malam ? Brightness.dark : Brightness.light,
  ).copyWith(
    primary: w.malam ? w.diLautRedup : w.laut,
    surface: w.kertas,
    onSurface: w.tinta,
    error: w.merah,
  );
  OutlineInputBorder tepi(Color c, [double tebal = 1.5]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: c, width: tebal),
      );
  return ThemeData(
    colorScheme: skema,
    fontFamily: 'Jakarta',
    scaffoldBackgroundColor: w.lautDalam,
    extensions: [w],
    textTheme: ThemeData(brightness: skema.brightness)
        .textTheme
        .apply(fontFamily: 'Jakarta', bodyColor: w.tinta, displayColor: w.tinta)
        .copyWith(
          bodyMedium: TextStyle(fontSize: 15, height: 1.45, color: w.tinta),
          bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: w.tinta),
        ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: w.kertasRedup,
      hintStyle: TextStyle(color: w.tintaRedup),
      errorMaxLines: 3,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      border: tepi(Colors.transparent),
      enabledBorder: tepi(Colors.transparent),
      focusedBorder: tepi(skema.primary, 2),
      errorBorder: tepi(w.merah),
      focusedErrorBorder: tepi(w.merah, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: w.merahTua,
        foregroundColor: Colors.white,
        disabledBackgroundColor: w.garis,
        disabledForegroundColor: w.tintaRedup,
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontFamily: 'Jakarta', fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: w.tinta,
        minimumSize: const Size(64, 52),
        side: BorderSide(color: w.tintaRedup, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(fontFamily: 'Jakarta', fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: w.tinta,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontFamily: 'Jakarta', fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: w.malam ? w.diLaut : w.tinta,
      contentTextStyle: TextStyle(
        fontFamily: 'Jakarta',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: w.malam ? w.lautDalam : Colors.white,
      ),
    ),
  );
}

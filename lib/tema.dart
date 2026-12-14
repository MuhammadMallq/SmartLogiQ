import 'package:flutter/material.dart';

/// Palet warna SmartLogiQ bernuansa sistem gudang modern (WMS):
/// biru baja untuk struktur, kuning rambu untuk aksi cepat, dan indikator status jelas.
class Warna {
  static const baja = Color(0xFF142B44);
  static const bajaTerang = Color(0xFF1F4266);
  static const rambu = Color(0xFFF2A900);
  static const rambuLembut = Color(0xFFFFF4D6);
  static const lantai = Color(0xFFF1F4F8);
  static const lantaiGelap = Color(0xFF0E161E);
  static const kartuGelap = Color(0xFF17222D);
  static const garisTerang = Color(0xFFDDE3EA);
  static const garisGelap = Color(0xFF273646);
  static const aman = Color(0xFF1F8A55);
  static const peringatan = Color(0xFFD97706);
  static const bahaya = Color(0xFFD9383A);
  static const info = Color(0xFF1976D2);

  static Color kartu(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? kartuGelap
      : Colors.white;

  static Color garis(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? garisGelap
      : garisTerang;
}

/// Metadata gudang agar label dan kode seragam di seluruh halaman.
class InfoGudang {
  final String kode;
  final String kota;
  final String namaLengkap;

  const InfoGudang({
    required this.kode,
    required this.kota,
    required this.namaLengkap,
  });

  static const daftar = [
    InfoGudang(
      kode: 'GD-BDG',
      kota: 'Bandung',
      namaLengkap: 'Gudang Utama Bandung',
    ),
    InfoGudang(
      kode: 'GD-JKT',
      kota: 'Jakarta',
      namaLengkap: 'Hub Distribusi Jakarta',
    ),
    InfoGudang(
      kode: 'GD-SBY',
      kota: 'Surabaya',
      namaLengkap: 'Hub Timur Surabaya',
    ),
  ];

  static InfoGudang dariKode(String kode) {
    return daftar.firstWhere(
      (g) => g.kode == kode,
      orElse: () => InfoGudang(kode: kode, kota: kode, namaLengkap: kode),
    );
  }
}

/// Pemformat angka dan tanggal sederhana yang konsisten di UI gudang.
String formatRupiah(double nilai) {
  final str = nilai.toStringAsFixed(0);
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return 'Rp$buffer';
}

String formatTanggalSingkat(DateTime tanggal) {
  const bulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${tanggal.day} ${bulan[tanggal.month - 1]} ${tanggal.year}';
}

ThemeData temaSmartLogiq(Brightness terang) {
  final gelap = terang == Brightness.dark;
  final skema = ColorScheme.fromSeed(seedColor: Warna.baja, brightness: terang)
      .copyWith(
        primary: gelap ? const Color(0xFF93BCE6) : Warna.baja,
        onPrimary: gelap ? const Color(0xFF0D1E30) : Colors.white,
        secondary: Warna.rambu,
        onSecondary: Colors.black,
        surface: gelap ? Warna.lantaiGelap : Warna.lantai,
        surfaceContainerLowest: gelap ? Warna.kartuGelap : Colors.white,
        error: gelap ? const Color(0xFFFF7A7A) : Warna.bahaya,
        outlineVariant: gelap ? Warna.garisGelap : Warna.garisTerang,
      );
  final kartu = gelap ? Warna.kartuGelap : Colors.white;
  final garis = gelap ? Warna.garisGelap : Warna.garisTerang;
  final sudut = BorderRadius.circular(14);
  final sudutKontrol = BorderRadius.circular(12);

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: skema.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: gelap ? const Color(0xFF102030) : Warna.baja,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 2,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: kartu,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: sudut,
        side: BorderSide(color: garis),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kartu,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: sudutKontrol,
        borderSide: BorderSide(color: garis),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: sudutKontrol,
        borderSide: BorderSide(color: garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: sudutKontrol,
        borderSide: BorderSide(color: skema.primary, width: 1.6),
      ),
    ),
    // Tombol tinggi agar nyaman ditekan petugas di area gudang
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        shape: RoundedRectangleBorder(borderRadius: sudutKontrol),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 46),
        side: BorderSide(color: garis),
        shape: RoundedRectangleBorder(borderRadius: sudutKontrol),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      side: BorderSide(color: garis),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: kartu,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Warna.rambu,
      foregroundColor: Colors.black,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      extendedTextStyle: const TextStyle(
        fontWeight: FontWeight.w800,
        letterSpacing: 0.1,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: kartu,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Warna.rambu.withValues(alpha: gelap ? 0.25 : 0.28),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final aktif = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
          color: aktif
              ? (gelap ? Colors.white : Warna.baja)
              : skema.onSurfaceVariant,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final aktif = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 24,
          color: aktif
              ? (gelap ? Warna.rambu : Warna.baja)
              : skema.onSurfaceVariant,
        );
      }),
    ),
  );
}

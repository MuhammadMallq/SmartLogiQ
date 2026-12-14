import 'package:flutter/material.dart';

import 'data/preferensi.dart';
import 'data/stok_repository.dart';
import 'layanan/sinkronisasi.dart';
import 'tampilan/rangka_page.dart';
import 'tema.dart';

// Notifier global untuk perubahan mode tema secara reaktif
final ValueNotifier<ThemeMode> temaAppNotifier = ValueNotifier<ThemeMode>(
  ThemeMode.light,
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Tugas 3: Ambil preferensi mode gelap saat aplikasi pertama kali dimuat
  final pref = Preferensi();
  final isDark = await pref.modeGelap();
  temaAppNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  // Offline-first: kirim antrean saat dibuka, setiap ada perubahan, dan berkala
  final sinkron = LayananSinkron.instance;
  StokRepository.instance.setelahBerubah = sinkron.sinkronkan;
  sinkron.mulaiBerkala();
  runApp(const SmartLogiqApp());
}

class SmartLogiqApp extends StatelessWidget {
  const SmartLogiqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: temaAppNotifier,
      builder: (context, modeTema, _) {
        return MaterialApp(
          title: 'SmartLogiQ',
          debugShowCheckedModeBanner: false,
          themeMode: modeTema,
          theme: temaSmartLogiq(Brightness.light),
          darkTheme: temaSmartLogiq(Brightness.dark),
          home: const RangkaPage(),
        );
      },
    );
  }
}

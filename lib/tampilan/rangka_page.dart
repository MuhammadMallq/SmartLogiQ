import 'package:flutter/material.dart';

import '../tema.dart';
import 'beranda_page.dart';
import 'daftar_pengiriman_page.dart';
import 'stok_page.dart';

/// Navigasi utama aplikasi gudang. Halaman dibangun ulang saat dipilih agar datanya terbaru.
class RangkaPage extends StatefulWidget {
  const RangkaPage({super.key});

  @override
  State<RangkaPage> createState() => _RangkaPageState();
}

class _RangkaPageState extends State<RangkaPage> {
  int _indeks = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_indeks) {
        0 => const BerandaPage(),
        1 => const StokPage(),
        _ => const DaftarPengirimanPage(),
      },
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Warna.garis(context))),
        ),
        child: NavigationBar(
          selectedIndex: _indeks,
          onDestinationSelected: (i) => setState(() => _indeks = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2_rounded),
              label: 'Stok',
            ),
            NavigationDestination(
              icon: Icon(Icons.local_shipping_outlined),
              selectedIcon: Icon(Icons.local_shipping_rounded),
              label: 'Pengiriman',
            ),
          ],
        ),
      ),
    );
  }
}

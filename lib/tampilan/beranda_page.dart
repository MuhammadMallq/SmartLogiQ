import 'package:flutter/material.dart';

import '../data/preferensi.dart';
import '../data/stok_repository.dart';
import '../layanan/sinkronisasi.dart';
import '../main.dart';
import '../model/stok.dart';
import '../tema.dart';
import '../widget/panel_stok.dart';
import 'pindai_page.dart';

/// Ringkasan kerja petugas gudang: apa yang perlu ditangani sekarang
class BerandaPage extends StatefulWidget {
  const BerandaPage({super.key});

  @override
  State<BerandaPage> createState() => _BerandaPageState();
}

class _BerandaPageState extends State<BerandaPage> {
  final _pref = Preferensi();
  String _gudang = 'GD-BDG';
  List<Stok> _semua = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final gudang = await _pref.ambilGudangTerakhir();
      final semua = await StokRepository.instance.ambilSemua();
      if (!mounted) return;
      setState(() {
        _gudang = gudang;
        _semua = semua;
      });
    } catch (e) {
      debugPrint('Gagal memuat ringkasan: $e');
    }
  }

  Future<void> _pilihGudang(String kode) async {
    setState(() => _gudang = kode);
    await _pref.simpanGudangTerakhir(kode);
  }

  Future<void> _pindai() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PindaiPage()),
    );
    if (mounted) await _muat();
  }

  Future<void> _tambahRestokCepat(Stok s) async {
    await StokRepository.instance.perbarui(s.salinDengan(jumlah: s.jumlah + 5));
    await _muat();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('+5 unit ditambahkan ke ${s.namaBarang}'),
      ),
    );
  }

  Future<void> _gantiTema() async {
    final gelap = temaAppNotifier.value != ThemeMode.dark;
    await _pref.setModeGelap(gelap);
    temaAppNotifier.value = gelap ? ThemeMode.dark : ThemeMode.light;
  }

  Widget _kartuKpi({
    required String label,
    required int nilai,
    required IconData ikon,
    required Color aksen,
  }) {
    final skema = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: aksen, width: 3.5)),
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: aksen.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(ikon, size: 18, color: aksen),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '$nilai',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  color: aksen == skema.error ? skema.error : skema.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: skema.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final infoGudang = InfoGudang.dariKode(_gudang);
    final isi = _semua.where((s) => s.kodeGudang == _gudang).toList();
    final unit = isi.fold<int>(0, (a, s) => a + s.jumlah);
    final kritis = isi.where((s) => s.kritis).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Warna.rambu,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.warehouse_rounded,
                size: 18,
                color: Colors.black,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SmartLogiQ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Operasional Gudang',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _muat,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat ulang data',
          ),
          IconButton(
            onPressed: _gantiTema,
            icon: Icon(
              gelap ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            ),
            tooltip: 'Ganti tema',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _muat,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            // Header komando gudang aktif & pemilih lokasi gudang
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gelap
                      ? [const Color(0xFF102030), const Color(0xFF162C42)]
                      : [Warna.baja, Warna.bajaTerang],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Warna.rambu,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${infoGudang.namaLengkap} (${infoGudang.kode})',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: InfoGudang.daftar.map((g) {
                      final dipilih = g.kode == _gudang;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: g.kode == InfoGudang.daftar.last.kode ? 0 : 8,
                          ),
                          child: InkWell(
                            onTap: () => _pilihGudang(g.kode),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.symmetric(
                                vertical: 9,
                                horizontal: 8,
                              ),
                              decoration: BoxDecoration(
                                color: dipilih
                                    ? Warna.rambu
                                    : Colors.white.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: dipilih
                                      ? Warna.rambu
                                      : Colors.white.withValues(alpha: 0.18),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    g.kota,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: dipilih
                                          ? Colors.black
                                          : Colors.white,
                                    ),
                                  ),
                                  Text(
                                    g.kode,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: dipilih
                                          ? Colors.black87
                                          : Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            StatusSinkron(layanan: LayananSinkron.instance),

            // Kartu metrik operasional gudang
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
              child: Row(
                children: [
                  _kartuKpi(
                    label: 'Unit',
                    nilai: unit,
                    ikon: Icons.widgets_rounded,
                    aksen: Warna.info,
                  ),
                  const SizedBox(width: 8),
                  _kartuKpi(
                    label: 'Jenis barang',
                    nilai: isi.length,
                    ikon: Icons.category_rounded,
                    aksen: skema.primary,
                  ),
                  const SizedBox(width: 8),
                  _kartuKpi(
                    label: 'Stok menipis',
                    nilai: kritis.length,
                    ikon: Icons.warning_amber_rounded,
                    aksen: kritis.isEmpty ? Warna.aman : skema.error,
                  ),
                ],
              ),
            ),

            // Aksi cepat pemindaian bongkar muat
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Warna.rambu,
                  foregroundColor: Colors.black,
                  minimumSize: const Size.fromHeight(54),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _pindai,
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
                label: const Text(
                  'Pindai barang masuk',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                ),
              ),
            ),

            // Bagian Peringatan Restok
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.priority_high_rounded, size: 18),
                      SizedBox(width: 6),
                      Text(
                        'Perlu restok',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: (kritis.isEmpty ? Warna.aman : skema.error)
                          .withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      kritis.isEmpty ? 'Aman' : '${kritis.length} SKU',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: kritis.isEmpty ? Warna.aman : skema.error,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (kritis.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Warna.aman.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            color: Warna.aman,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Tidak ada barang di bawah batas minimum.',
                            style: TextStyle(
                              color: skema.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            for (final s in kritis)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        left: BorderSide(color: skema.error, width: 5),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: skema.error.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      s.kodeBarang,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: skema.error,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      s.namaBarang,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Sisa ${s.jumlah} unit • Minimum ${s.stokMinimum} unit',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: skema.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: s.stokMinimum <= 0
                                      ? 0
                                      : (s.jumlah / s.stokMinimum).clamp(0.0, 1.0),
                                  minHeight: 5,
                                  backgroundColor:
                                      skema.error.withValues(alpha: 0.14),
                                  color: skema.error,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonal(
                          onPressed: () => _tambahRestokCepat(s),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text(
                            '+5 Unit',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // Pantauan seluruh jaringan gudang
            const Padding(
              padding: EdgeInsets.fromLTRB(14, 12, 14, 8),
              child: Row(
                children: [
                  Icon(Icons.hub_outlined, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Ringkasan Jaringan Gudang',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            RingkasanGudang(
              daftar: _semua,
              gudangAktif: _gudang,
              onPilihGudang: _pilihGudang,
            ),
          ],
        ),
      ),
    );
  }
}

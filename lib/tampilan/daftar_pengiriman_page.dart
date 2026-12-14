import 'package:flutter/material.dart';

import '../data/data_contoh.dart';
import '../data/pengiriman_repository.dart';
import '../model/pengiriman.dart';
import '../widget/kartu_pengiriman.dart';
import '../widget/ringkasan_pengiriman.dart';
import 'detail_pengiriman_page.dart';
import 'form_pengiriman_page.dart';
import 'order_page.dart';
import 'peta_armada_page.dart';

class DaftarPengirimanPage extends StatefulWidget {
  const DaftarPengirimanPage({super.key});

  @override
  State<DaftarPengirimanPage> createState() => _DaftarPengirimanPageState();
}

class _DaftarPengirimanPageState extends State<DaftarPengirimanPage> {
  final _repo = PengirimanRepository.instance;
  late List<Pengiriman> _daftar;
  String _filterStatus = 'Semua';

  @override
  void initState() {
    super.initState();
    _daftar = List<Pengiriman>.from(dataPengiriman);
    _muatSimpananLokal();
  }

  Future<void> _muatSimpananLokal() async {
    try {
      final lokal = await _repo.ambilSemua();
      if (!mounted) return;
      if (lokal.isNotEmpty) {
        setState(() => _daftar = lokal);
      } else {
        await _repo.simpanSemua(_daftar);
      }
    } catch (e) {
      debugPrint('Gagal memuat data lokal: $e');
    }
  }

  List<Pengiriman> get _hasilSaring => _filterStatus == 'Semua'
      ? _daftar
      : _daftar.where((p) => p.status == _filterStatus).toList();

  Future<void> _bukaFormulir() async {
    // Tugas 2: Mengirimkan daftar resi yang sudah ada untuk pengecekan duplikat
    final listResi = _daftar.map((e) => e.resi).toList();

    final hasil = await Navigator.push<Pengiriman>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPengirimanPage(daftarResiAda: listResi),
      ),
    );

    if (hasil != null) {
      setState(() => _daftar.insert(0, hasil));
      await _repo.simpanSemua(_daftar);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengiriman ${hasil.resi} berhasil ditambahkan'),
        ),
      );
    }
  }

  Future<void> _bukaDetail(Pengiriman item) async {
    // Menunggu resi yang dikembalikan dari DetailPengirimanPage
    final resiDihapus = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => DetailPengirimanPage(pengiriman: item)),
    );

    // Jika ada resi yang dikembalikan (artinya pengguna menekan tombol Hapus)
    if (resiDihapus != null) {
      setState(() {
        _daftar.removeWhere((p) => p.resi.trim() == resiDihapus.trim());
      });
      await _repo.hapus(resiDihapus.trim());
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pengiriman $resiDihapus berhasil dihapus')),
      );
    } else if (mounted) {
      // Segarkan tampilan dan pastikan perubahan tersimpan lokal
      await _repo.simpan(item);
      if (mounted) setState(() {});
    }
  }

  int _hitungStatus(String status) {
    if (status == 'Semua') return _daftar.length;
    return _daftar.where((p) => p.status == status).length;
  }

  @override
  Widget build(BuildContext context) {
    const opsi = ['Semua', 'Menunggu Pickup', 'Dalam Perjalanan', 'Diterima'];
    final skema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Daftar Pengiriman'),
            Text(
              'Manifest & Pelacakan Distribusi',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_sync_outlined),
            tooltip: 'Order Layanan Web',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const OrderPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            tooltip: 'Peta Armada',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PetaArmadaPage(daftarPengiriman: _daftar),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          RingkasanPengiriman(
            totalPengiriman: _daftar.length,
            totalNilaiBarang: _daftar.fold<double>(
              0,
              (total, p) => total + p.nilaiBarang,
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
            child: Row(
              children: opsi.map((o) {
                final jumlah = _hitungStatus(o);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('$o ($jumlah)'),
                    selected: _filterStatus == o,
                    onSelected: (_) => setState(() => _filterStatus = o),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Row(
              children: [
                Text(
                  'Menampilkan ${_hasilSaring.length} dari ${_daftar.length} data',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: skema.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _hasilSaring.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.local_shipping_outlined,
                          size: 48,
                          color: skema.outline,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tidak ada data pengiriman',
                          style: TextStyle(color: skema.onSurfaceVariant),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: _hasilSaring.length,
                    itemBuilder: (context, i) {
                      final item = _hasilSaring[i];
                      return KartuPengiriman(
                        pengiriman: item,
                        onTap: () => _bukaDetail(item),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormulir,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Pengiriman Baru'),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../data/preferensi.dart';
import '../data/stok_repository.dart';
import '../layanan/sinkronisasi.dart';
import '../model/stok.dart';
import '../tema.dart';
import '../widget/label_stok.dart';
import '../widget/panel_stok.dart';
import 'pindai_page.dart';

class StokPage extends StatefulWidget {
  const StokPage({super.key});

  @override
  State<StokPage> createState() => _StokPageState();
}

class _StokPageState extends State<StokPage> {
  final _repo = StokRepository.instance;
  final _pref = Preferensi();
  final _cariC = TextEditingController();

  List<Stok> _daftar = [];
  String _gudang = 'GD-BDG';
  String _kataKunci = '';
  String _filterKondisi = 'Semua';
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  @override
  void dispose() {
    _cariC.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    setState(() => _memuat = true);
    _gudang = await _pref.ambilGudangTerakhir();
    // Tugas 2: Memanggil ambilSemua dengan parameter kataKunci untuk pencarian Filter.matchesRegExp
    final data = await _repo.ambilSemua(
      kodeGudang: _gudang,
      kataKunci: _kataKunci,
    );
    if (!mounted) return;
    setState(() {
      _daftar = data;
      _memuat = false;
    });
  }

  List<Stok> get _hasilTampil {
    switch (_filterKondisi) {
      case 'Menipis':
        return _daftar.where((s) => s.kritis).toList();
      case 'Aman':
        return _daftar.where((s) => !s.kritis).toList();
      default:
        return _daftar;
    }
  }

  // Tugas 1: Formulir Penambahan Stok dengan Validasi (Menggantikan Tombol Data Contoh)
  Future<void> _tampilkanFormTambahStok() async {
    final formKey = GlobalKey<FormState>();
    final kodeC = TextEditingController();
    final namaC = TextEditingController();
    final jumlahC = TextEditingController();
    final minimumC = TextEditingController(text: '10');
    String gudangPilihan = _gudang;

    final berhasil = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Warna.rambu.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.add_box_rounded,
                      color: Warna.baja,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Tambah Stok Barang',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: kodeC,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Kode Barang',
                          hintText: 'Contoh: B-1001',
                          prefixIcon: Icon(Icons.qr_code),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Kode barang wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: namaC,
                        decoration: const InputDecoration(
                          labelText: 'Nama Barang',
                          hintText: 'Contoh: Laptop ThinkPad',
                          prefixIcon: Icon(Icons.inventory),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Nama barang wajib diisi';
                          }
                          if (v.trim().length < 3) {
                            return 'Nama barang minimal 3 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: jumlahC,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah Unit',
                          hintText: 'Contoh: 50',
                          prefixIcon: Icon(Icons.numbers),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Jumlah unit wajib diisi';
                          }
                          final angka = int.tryParse(v.trim());
                          if (angka == null) {
                            return 'Jumlah harus berupa bilangan bulat';
                          }
                          if (angka < 0) {
                            return 'Jumlah tidak boleh bernilai negatif';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: minimumC,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Batas Stok Minimum',
                          prefixIcon: Icon(Icons.warning_amber),
                        ),
                        validator: (v) {
                          final angka = int.tryParse(v?.trim() ?? '');
                          if (angka == null || angka < 0) {
                            return 'Isi bilangan bulat 0 atau lebih';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: gudangPilihan,
                        decoration: const InputDecoration(
                          labelText: 'Kode Gudang',
                          prefixIcon: Icon(Icons.warehouse),
                        ),
                        items: InfoGudang.daftar
                            .map(
                              (g) => DropdownMenuItem(
                                value: g.kode,
                                child: Text('${g.kode} (${g.kota})'),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => gudangPilihan = val);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Batal'),
                ),
                FilledButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Simpan'),
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final stokBaru = Stok(
                        kodeBarang: kodeC.text.trim().toUpperCase(),
                        namaBarang: namaC.text.trim(),
                        kodeGudang: gudangPilihan,
                        jumlah: int.parse(jumlahC.text.trim()),
                        diperbaruiPada: DateTime.now(),
                        stokMinimum: int.parse(minimumC.text.trim()),
                      );
                      await _repo.simpan(stokBaru);
                      if (ctx.mounted) Navigator.pop(ctx, true);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );

    if (berhasil == true) {
      if (gudangPilihan != _gudang) {
        await _pref.simpanGudangTerakhir(gudangPilihan);
      }
      await _muat();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data stok baru berhasil ditambahkan')),
      );
    }
    kodeC.dispose();
    namaC.dispose();
    jumlahC.dispose();
    minimumC.dispose();
  }

  // Opsi menghapus seluruh data stok di gudang
  Future<void> _kosongkanData() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kosongkan Semua Data'),
        content: const Text(
          'Apakah Anda yakin ingin menghapus seluruh data stok? Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );

    if (ya == true) {
      await _repo.kosongkan();
      await _muat();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seluruh data stok telah dibersihkan')),
      );
    }
  }

  Future<void> _ubahJumlah(Stok stok, int delta) async {
    final baru = stok.jumlah + delta;
    if (baru < 0) return;
    await _repo.perbarui(stok.salinDengan(jumlah: baru));
    await _muat();
  }

  Future<void> _hapus(Stok stok) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus data stok'),
        content: Text('Hapus ${stok.namaBarang} dari gudang $_gudang?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (ya == true && stok.id != null) {
      await _repo.hapus(stok.id!);
      await _muat();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Stok ${stok.namaBarang} berhasil dihapus')),
      );
    }
  }

  Future<void> _gantiGudang(String gudangBaru) async {
    await _pref.simpanGudangTerakhir(gudangBaru);
    await _muat();
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final infoGudang = InfoGudang.dariKode(_gudang);
    final total = _daftar.fold<int>(0, (a, s) => a + s.jumlah);
    final jumlahKritis = _daftar.where((s) => s.kritis).length;
    final tampil = _hasilTampil;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stok Gudang $_gudang'),
            Text(
              infoGudang.namaLengkap,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded),
            tooltip: 'Pindai Kode Barang',
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PindaiPage()),
              );
              if (mounted) {
                await _muat();
              }
            },
          ),
          // Menu Pilihan Gudang & Opsi Bersihkan Data
          PopupMenuButton<String>(
            icon: const Icon(Icons.warehouse_outlined),
            tooltip: 'Pilih Gudang & Opsi',
            onSelected: (val) {
              if (val == 'kosongkan') {
                _kosongkanData();
              } else {
                _gantiGudang(val);
              }
            },
            itemBuilder: (_) => [
              for (final g in InfoGudang.daftar)
                PopupMenuItem(
                  value: g.kode,
                  child: Row(
                    children: [
                      Icon(
                        g.kode == _gudang
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 18,
                        color: g.kode == _gudang ? Warna.rambu : null,
                      ),
                      const SizedBox(width: 8),
                      Text('Gudang ${g.kota} (${g.kode})'),
                    ],
                  ),
                ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                value: 'kosongkan',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Kosongkan Semua Data',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          StatusSinkron(layanan: LayananSinkron.instance),
          // Bilah ringkasan stok cepat
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _RingkasanItem(
                        label: 'Total Unit',
                        nilai: '$total',
                        ikon: Icons.inventory_2_outlined,
                        warna: Warna.info,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 28,
                      color: Warna.garis(context),
                    ),
                    Expanded(
                      child: _RingkasanItem(
                        label: 'Jenis SKU',
                        nilai: '${_daftar.length}',
                        ikon: Icons.qr_code_2_rounded,
                        warna: skema.primary,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 28,
                      color: Warna.garis(context),
                    ),
                    Expanded(
                      child: _RingkasanItem(
                        label: 'Menipis',
                        nilai: '$jumlahKritis',
                        ikon: Icons.warning_amber_rounded,
                        warna: jumlahKritis > 0 ? skema.error : Warna.aman,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Tugas 2: Fitur Pencarian Nama Barang
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
            child: TextField(
              controller: _cariC,
              decoration: InputDecoration(
                hintText: 'Cari nama barang di $_gudang...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _cariC.clear();
                          _kataKunci = '';
                          _muat();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onChanged: (val) {
                _kataKunci = val;
                _muat();
              },
            ),
          ),
          // Chip filter kondisi stok
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
            child: Row(
              children: ['Semua', 'Menipis', 'Aman'].map((opsi) {
                final dipilih = _filterKondisi == opsi;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(opsi),
                    selected: dipilih,
                    onSelected: (_) => setState(() => _filterKondisi = opsi),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _memuat
                ? const Center(child: CircularProgressIndicator())
                : tampil.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _kataKunci.isNotEmpty
                                ? Icons.search_off_rounded
                                : Icons.inventory_2_outlined,
                            size: 52,
                            color: skema.outline,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _kataKunci.isNotEmpty
                                ? 'Tidak ada barang cocok dengan "$_kataKunci"'
                                : _filterKondisi != 'Semua'
                                ? 'Tidak ada barang dengan status $_filterKondisi'
                                : 'Belum ada data stok di gudang $_gudang',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: skema.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _muat,
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 88),
                      itemCount: tampil.length,
                      itemBuilder: (context, i) {
                        final s = tampil[i];
                        return LabelStok(
                          stok: s,
                          onKurang: () => _ubahJumlah(s, -1),
                          onTambah: () => _ubahJumlah(s, 1),
                          onHapus: () => _hapus(s),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilkanFormTambahStok,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Stok'),
      ),
    );
  }
}

class _RingkasanItem extends StatelessWidget {
  final String label;
  final String nilai;
  final IconData ikon;
  final Color warna;

  const _RingkasanItem({
    required this.label,
    required this.nilai,
    required this.ikon,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(ikon, size: 18, color: warna),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              nilai,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: skema.onSurfaceVariant),
            ),
          ],
        ),
      ],
    );
  }
}

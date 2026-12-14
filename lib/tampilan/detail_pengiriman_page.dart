import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/layanan_lokasi.dart';
import '../data/pengiriman_repository.dart';
import '../model/pengiriman.dart';
import '../tema.dart';
import 'peta_armada_page.dart';

class DetailPengirimanPage extends StatefulWidget {
  final Pengiriman pengiriman;

  const DetailPengirimanPage({super.key, required this.pengiriman});

  @override
  State<DetailPengirimanPage> createState() => _DetailPengirimanPageState();
}

class _DetailPengirimanPageState extends State<DetailPengirimanPage> {
  final _layananLokasi = LayananLokasi();
  final _picker = ImagePicker();
  bool _sedangCatatLokasi = false;
  bool _sedangAmbilFoto = false;

  void _tampilkanDialogKonfirmasi(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Konfirmasi Hapus'),
          content: Text(
            'Apakah Anda yakin ingin menghapus data pengiriman resi ${widget.pengiriman.resi}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(dialogContext); // 1. Tutup AlertDialog
                Navigator.pop(
                  context,
                  widget.pengiriman.resi,
                ); // 2. Kembalikan resi ke halaman daftar
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  /// Modul 10 Tugas 2: Mengubah status menjadi Diterima sambil mencatat koordinat lokasi
  Future<void> _tandaiDiterima() async {
    setState(() => _sedangCatatLokasi = true);
    try {
      final pos = await _layananLokasi.posisiSekarang();
      if (!mounted) return;
      setState(() {
        widget.pengiriman.catatDiterima(
          latitude: pos.latitude,
          longitude: pos.longitude,
          ketelitian: pos.accuracy,
        );
        _sedangCatatLokasi = false;
      });
      await PengirimanRepository.instance.simpan(widget.pengiriman);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status Diterima tercatat di ${pos.latitude.toStringAsFixed(5)}, '
            '${pos.longitude.toStringAsFixed(5)} (±${pos.accuracy.toStringAsFixed(0)} m)',
          ),
        ),
      );
    } on LokasiDitolak catch (e) {
      if (!mounted) return;
      setState(() => _sedangCatatLokasi = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.pesan)));
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangCatatLokasi = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mencatat koordinat: $e')));
    }
  }

  /// Modul 10 Tugas 3: Mengambil foto bukti serah terima menggunakan image_picker
  Future<void> _ambilFoto(ImageSource sumber) async {
    setState(() => _sedangAmbilFoto = true);
    try {
      final XFile? berkas = await _picker.pickImage(
        source: sumber,
        imageQuality: 80,
        maxWidth: 1280,
      );
      if (berkas == null) {
        if (mounted) setState(() => _sedangAmbilFoto = false);
        return;
      }
      final bytes = await berkas.readAsBytes();
      if (!mounted) return;
      setState(() {
        widget.pengiriman.fotoBuktiBytes = bytes;
        widget.pengiriman.namaFotoBukti = berkas.name;
        _sedangAmbilFoto = false;
      });
      await PengirimanRepository.instance.simpan(widget.pengiriman);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Foto bukti tersimpan: ${berkas.name}')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangAmbilFoto = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengambil foto: $e')));
    }
  }

  void _hapusFotoBukti() {
    setState(() {
      widget.pengiriman.fotoBuktiBytes = null;
      widget.pengiriman.namaFotoBukti = null;
    });
    PengirimanRepository.instance.simpan(widget.pengiriman);
  }

  int _indeksTahap(String status) {
    switch (status) {
      case 'Diterima':
        return 2;
      case 'Dalam Perjalanan':
      case 'Tiba di Kota Tujuan':
        return 1;
      default:
        return 0;
    }
  }

  Widget _barisInfo(
    BuildContext context,
    IconData ikon,
    String label,
    String nilai, {
    bool tebal = false,
  }) {
    final skema = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(ikon, size: 17, color: skema.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: skema.onSurfaceVariant),
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              fontSize: 13,
              fontWeight: tebal ? FontWeight.w800 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pengiriman;
    final skema = Theme.of(context).colorScheme;
    final sudahDiterima = p.status == 'Diterima';
    final punyaKoordinat =
        p.latitudeDiterima != null && p.longitudeDiterima != null;
    final tahapAktif = _indeksTahap(p.status);
    final warnaStatus = sudahDiterima
        ? Warna.aman
        : (tahapAktif == 1 ? Warna.peringatan : Warna.info);

    return Scaffold(
      appBar: AppBar(
        title: Text('Detail: ${p.resi}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Hapus Pengiriman',
            onPressed: () => _tampilkanDialogKonfirmasi(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kartu Header Manifest & Lini Masa Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: skema.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Resi: ${p.resi}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: warnaStatus.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            p.status,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: warnaStatus,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Lini masa 3 tahap distribusi
                    Row(
                      children: [
                        _TahapItem(
                          label: 'Pickup',
                          aktif: tahapAktif >= 0,
                          warna: warnaStatus,
                        ),
                        Expanded(
                          child: Divider(
                            thickness: 2,
                            color: tahapAktif >= 1
                                ? warnaStatus
                                : Warna.garis(context),
                          ),
                        ),
                        _TahapItem(
                          label: 'Perjalanan',
                          aktif: tahapAktif >= 1,
                          warna: warnaStatus,
                        ),
                        Expanded(
                          child: Divider(
                            thickness: 2,
                            color: tahapAktif >= 2
                                ? Warna.aman
                                : Warna.garis(context),
                          ),
                        ),
                        _TahapItem(
                          label: 'Diterima',
                          aktif: tahapAktif >= 2,
                          warna: Warna.aman,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1),
                    const SizedBox(height: 8),
                    _barisInfo(
                      context,
                      Icons.route_rounded,
                      'Rute Pengiriman',
                      '${p.asal.kota} → ${p.kotaTujuan}',
                      tebal: true,
                    ),
                    _barisInfo(
                      context,
                      Icons.inventory_2_outlined,
                      'Nama Barang',
                      p.barang.nama,
                    ),
                    _barisInfo(
                      context,
                      Icons.payments_outlined,
                      'Harga Satuan',
                      formatRupiah(p.barang.hargaSatuan),
                    ),
                    _barisInfo(
                      context,
                      Icons.numbers_rounded,
                      'Jumlah',
                      '${p.jumlah} ${p.barang.satuan}',
                    ),
                    _barisInfo(
                      context,
                      Icons.calculate_outlined,
                      'Total Nilai',
                      formatRupiah(p.nilaiBarang),
                      tebal: true,
                    ),
                    _barisInfo(
                      context,
                      Icons.calendar_today_outlined,
                      'Tanggal Kirim',
                      formatTanggalSingkat(p.tanggalKirim),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Bagian Tugas 2: Status Diterima & Pencatatan Koordinat
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 20,
                          color: sudahDiterima ? Warna.aman : skema.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Serah Terima & Koordinat Lokasi',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (!sudahDiterima)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _sedangCatatLokasi
                              ? null
                              : _tandaiDiterima,
                          icon: _sedangCatatLokasi
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.check_circle_outline_rounded),
                          label: Text(
                            _sedangCatatLokasi
                                ? 'Membaca Koordinat...'
                                : 'Tandai Diterima & Catat Koordinat',
                          ),
                        ),
                      )
                    else if (punyaKoordinat) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Warna.aman.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Warna.aman.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Koordinat diterima: '
                              '${p.latitudeDiterima!.toStringAsFixed(6)}, '
                              '${p.longitudeDiterima!.toStringAsFixed(6)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Ketelitian GPS: ±${p.ketelitianDiterima?.toStringAsFixed(0) ?? "-"} meter',
                              style: TextStyle(
                                fontSize: 12,
                                color: skema.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    PetaArmadaPage(daftarPengiriman: [p]),
                              ),
                            );
                          },
                          icon: const Icon(Icons.map_outlined),
                          label: const Text('Lihat Titik di Peta'),
                        ),
                      ),
                    ] else
                      Text(
                        'Status sudah Diterima (belum ada koordinat tercatat).',
                        style: TextStyle(color: skema.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Bagian Tugas 3: Pengambilan Foto Bukti Serah Terima (image_picker)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.photo_camera_back_outlined,
                          size: 20,
                          color: skema.primary,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Foto Bukti Serah Terima',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (p.fotoBuktiBytes != null) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.memory(
                          p.fotoBuktiBytes!,
                          width: double.infinity,
                          height: 220,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.attach_file_rounded,
                            size: 15,
                            color: skema.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              p.namaFotoBukti ?? 'bukti_serah_terima.jpg',
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _hapusFotoBukti,
                            icon: const Icon(Icons.close, size: 18),
                            label: const Text('Hapus Foto'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ] else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: skema.surfaceContainerHighest.withValues(
                            alpha: 0.4,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Warna.garis(context)),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 30,
                              color: skema.onSurfaceVariant,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Belum ada foto bukti serah terima.',
                              style: TextStyle(
                                fontSize: 12,
                                color: skema.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.tonalIcon(
                            onPressed: _sedangAmbilFoto
                                ? null
                                : () => _ambilFoto(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined),
                            label: const Text('Kamera'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _sedangAmbilFoto
                                ? null
                                : () => _ambilFoto(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined),
                            label: const Text('Galeri'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: skema.error,
                  side: BorderSide(color: skema.error.withValues(alpha: 0.4)),
                ),
                onPressed: () => _tampilkanDialogKonfirmasi(context),
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Hapus Data Pengiriman'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Warna.garis(context))),
          ),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            'Muhammad Malik Nur - 714240062',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: skema.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

class _TahapItem extends StatelessWidget {
  final String label;
  final bool aktif;
  final Color warna;

  const _TahapItem({
    required this.label,
    required this.aktif,
    required this.warna,
  });

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: aktif ? warna : skema.surfaceContainerHighest,
            border: Border.all(
              color: aktif ? warna : Warna.garis(context),
              width: 1.5,
            ),
          ),
          child: Icon(
            aktif ? Icons.check_rounded : Icons.circle,
            size: aktif ? 14 : 6,
            color: aktif ? Colors.white : skema.outline,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
            color: aktif ? skema.onSurface : skema.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

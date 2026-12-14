import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/preferensi.dart';
import '../data/stok_repository.dart';
import '../model/stok.dart';
import '../tema.dart';

class PindaiPage extends StatefulWidget {
  const PindaiPage({super.key});

  @override
  State<PindaiPage> createState() => _PindaiPageState();
}

class _PindaiPageState extends State<PindaiPage> {
  final MobileScannerController _kontrol = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final _repoStok = StokRepository.instance;
  final _pref = Preferensi();

  final List<String> _hasilPindai = [];
  final Map<String, Stok> _stokTerupdate = {};
  DateTime _terakhir = DateTime.fromMillisecondsSinceEpoch(0);
  String _gudangAktif = 'GD-BDG';

  @override
  void initState() {
    super.initState();
    _muatGudangAktif();
  }

  Future<void> _muatGudangAktif() async {
    final gudang = await _pref.ambilGudangTerakhir();
    if (!mounted) return;
    setState(() => _gudangAktif = gudang);
  }

  @override
  void dispose() {
    _kontrol.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    try {
      await _kontrol.toggleTorch();
    } on MobileScannerException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lampu kilat tidak tersedia: ${e.errorCode}')),
      );
    }
  }

  Future<void> _switchCamera() async {
    try {
      await _kontrol.switchCamera();
    } on MobileScannerException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengganti kamera: ${e.errorCode}')),
      );
    }
  }

  void _onDeteksi(BarcodeCapture capture) {
    final sekarang = DateTime.now();
    if (sekarang.difference(_terakhir) < const Duration(milliseconds: 800)) {
      return; // peredam pengulangan (debounce)
    }
    _terakhir = sekarang;

    for (final kode in capture.barcodes) {
      final nilai = kode.rawValue;
      if (nilai == null || _hasilPindai.contains(nilai)) continue;
      setState(() => _hasilPindai.insert(0, nilai));
      _tambahStokOtomatis(nilai);
    }
  }

  /// Modul 10 Tugas 1: Menambah 1 unit stok pada gudang aktif untuk kode terbaca
  Future<void> _tambahStokOtomatis(String nilai) async {
    try {
      final stok = await _repoStok.tambahSatuDariPindai(nilai, _gudangAktif);
      if (!mounted) return;
      setState(() => _stokTerupdate[nilai] = stok);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Kode terbaca: $nilai (+1 stok ${stok.kodeBarang} di $_gudangAktif, total: ${stok.jumlah})',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kode terbaca: $nilai (gagal perbarui stok: $e)'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pindai Kode Barang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on_rounded),
            tooltip: 'Lampu Kilat',
            onPressed: _toggleTorch,
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch_rounded),
            tooltip: 'Ganti Kamera',
            onPressed: _switchCamera,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 270,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _kontrol,
                  onDetect: _onDeteksi,
                  errorBuilder: (context, error) => Container(
                    color: const Color(0xFF0E161E),
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.videocam_off_outlined,
                            size: 48,
                            color: Colors.redAccent,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Kamera tidak dapat diakses.\n'
                            'Pastikan izin kamera telah diberikan pada browser.\n'
                            '(${error.errorCode.name})',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bingkai bidik pemindai gudang
                IgnorePointer(
                  child: Center(
                    child: SizedBox(
                      width: 210,
                      height: 150,
                      child: CustomPaint(painter: _BingkaiBidikPainter()),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 14,
                  right: 14,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Arahkan QR / Barcode ke area bidik',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Warna.kartu(context),
              border: Border(
                top: BorderSide(color: Warna.garis(context)),
                bottom: BorderSide(color: Warna.garis(context)),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 18,
                      color: Warna.rambu,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Barang terpindai: ${_hasilPindai.length}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: skema.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.warehouse_outlined,
                        size: 14,
                        color: skema.onPrimaryContainer,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Gudang: $_gudangAktif',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: skema.onPrimaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _hasilPindai.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.qr_code_2_rounded,
                            size: 48,
                            color: skema.outline,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Arahkan kamera ke kode QR atau barcode barang.\n'
                            'Setiap kode otomatis menambah +1 stok gudang aktif.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: skema.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 88),
                    itemCount: _hasilPindai.length,
                    itemBuilder: (context, i) {
                      final kode = _hasilPindai[i];
                      final stok = _stokTerupdate[kode];
                      final urutan = _hasilPindai.length - i;
                      final infoStok = stok == null
                          ? ''
                          : ' • Stok $_gudangAktif: ${stok.jumlah} unit';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Warna.rambu.withValues(
                                alpha: 0.2,
                              ),
                              child: const Icon(
                                Icons.qr_code_2_rounded,
                                color: Warna.baja,
                              ),
                            ),
                            title: Text(
                              kode,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              'Urutan bongkar muat ke-$urutan$infoStok',
                            ),
                            trailing: const Icon(
                              Icons.check_circle_rounded,
                              color: Warna.aman,
                              size: 20,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pop(context, _hasilPindai),
        icon: const Icon(Icons.check_rounded),
        label: const Text('Selesai'),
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

class _BingkaiBidikPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Warna.rambu
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const p = 24.0;
    // Kiri atas
    canvas.drawPath(
      Path()
        ..moveTo(0, p)
        ..lineTo(0, 0)
        ..lineTo(p, 0),
      paint,
    );
    // Kanan atas
    canvas.drawPath(
      Path()
        ..moveTo(size.width - p, 0)
        ..lineTo(size.width, 0)
        ..lineTo(size.width, p),
      paint,
    );
    // Kiri bawah
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height - p)
        ..lineTo(0, size.height)
        ..lineTo(p, size.height),
      paint,
    );
    // Kanan bawah
    canvas.drawPath(
      Path()
        ..moveTo(size.width - p, size.height)
        ..lineTo(size.width, size.height)
        ..lineTo(size.width, size.height - p),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/data_contoh.dart';
import '../model/barang.dart';
import '../model/pengiriman.dart';
import '../tema.dart';

class FormPengirimanPage extends StatefulWidget {
  final List<String> daftarResiAda;

  const FormPengirimanPage({super.key, this.daftarResiAda = const []});

  @override
  State<FormPengirimanPage> createState() => _FormPengirimanPageState();
}

class _FormPengirimanPageState extends State<FormPengirimanPage> {
  final _formKey = GlobalKey<FormState>();
  final _resiC = TextEditingController();
  final _namaBarangC = TextEditingController();
  final _hargaC = TextEditingController();
  final _jumlahC = TextEditingController();
  final _beratC = TextEditingController(); // Tugas 1: Field berat barang

  String _kotaTujuan = 'Surabaya';
  DateTime _tanggalKirim = DateTime.now();

  @override
  void dispose() {
    _resiC.dispose();
    _namaBarangC.dispose();
    _hargaC.dispose();
    _jumlahC.dispose();
    _beratC.dispose(); // Tugas 4: Wajib dilepas di dispose()
    super.dispose();
  }

  String? _wajib(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  String? _validasiResi(String? v) {
    final dasar = _wajib(v, 'Nomor resi');
    if (dasar != null) return dasar;

    final teks = v!.trim();
    final pola = RegExp(r'^SLG-\d{4}-\d{4}$');
    if (!pola.hasMatch(teks)) {
      return 'Format resi harus SLG-TAHUN-NOMOR, contoh SLG-2026-0010';
    }

    // Tugas 2: Pemeriksaan resi yang sudah ada pada daftar
    if (widget.daftarResiAda.contains(teks)) {
      return 'Nomor resi sudah terdaftar pada sistem';
    }

    return null;
  }

  String? _validasiAngka(String? v, String label, {double min = 1}) {
    final dasar = _wajib(v, label);
    if (dasar != null) return dasar;

    final angka = double.tryParse(v!.trim());
    if (angka == null) return '$label harus berupa angka';
    if (angka < min) return '$label minimal $min';
    return null;
  }

  // Tugas 1: Validasi berat barang (0.1 kg - 5000 kg)
  String? _validasiBerat(String? v) {
    final dasar = _wajib(v, 'Berat barang');
    if (dasar != null) return dasar;

    final val = double.tryParse(v!.trim().replaceAll(',', '.'));
    if (val == null) return 'Berat barang harus berupa angka';
    if (val < 0.1 || val > 5000) {
      return 'Berat barang harus di antara 0,1 kg dan 5000 kg';
    }
    return null;
  }

  String? _validasiTanggal() {
    final batas = DateTime.now().subtract(const Duration(days: 1));
    if (_tanggalKirim.isBefore(batas)) {
      return 'Tanggal kirim tidak boleh sebelum hari ini';
    }
    return null;
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalKirim,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (hasil != null) setState(() => _tanggalKirim = hasil);
  }

  void _simpan() {
    final pesanTanggal = _validasiTanggal();
    if (!_formKey.currentState!.validate() || pesanTanggal != null) {
      if (pesanTanggal != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(pesanTanggal)));
      }
      return;
    }

    final pengiriman = Pengiriman(
      resi: _resiC.text.trim(),
      asal: gudangBandung,
      kotaTujuan: _kotaTujuan,
      jumlah: int.parse(_jumlahC.text.trim()),
      barang: Barang(
        kode: 'B-${DateTime.now().millisecondsSinceEpoch % 10000}',
        nama: _namaBarangC.text.trim(),
        hargaSatuan: double.parse(_hargaC.text.trim()),
        jumlah: int.parse(_jumlahC.text.trim()),
        beratKg: double.parse(_beratC.text.trim().replaceAll(',', '.')),
      ),
      tanggalKirim: _tanggalKirim,
      status: 'Menunggu Pickup',
    );

    Navigator.pop(context, pengiriman);
  }

  Widget _kartuBagian({
    required IconData ikon,
    required String judul,
    required List<Widget> anak,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(ikon, size: 18, color: Warna.rambu),
                const SizedBox(width: 8),
                Text(
                  judul,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...anak,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const kota = ['Surabaya', 'Makassar', 'Medan', 'Denpasar', 'Jayapura'];
    return Scaffold(
      appBar: AppBar(title: const Text('Pengiriman Baru')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            _kartuBagian(
              ikon: Icons.receipt_long_rounded,
              judul: 'Identitas Resi & Rute',
              anak: [
                TextFormField(
                  controller: _resiC,
                  decoration: const InputDecoration(
                    labelText: 'Nomor Resi',
                    hintText: 'SLG-2026-0010',
                    prefixIcon: Icon(Icons.qr_code_2_rounded),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: _validasiResi,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _kotaTujuan,
                  decoration: const InputDecoration(
                    labelText: 'Kota Tujuan',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  items: kota
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) => setState(() => _kotaTujuan = v!),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _kartuBagian(
              ikon: Icons.inventory_2_outlined,
              judul: 'Detail Muatan Barang',
              anak: [
                TextFormField(
                  controller: _namaBarangC,
                  decoration: const InputDecoration(
                    labelText: 'Nama Barang',
                    prefixIcon: Icon(Icons.label_outline_rounded),
                  ),
                  validator: (v) => _wajib(v, 'Nama barang'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hargaC,
                  decoration: const InputDecoration(
                    labelText: 'Harga Satuan (Rp)',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => _validasiAngka(v, 'Harga satuan', min: 1000),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _jumlahC,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah',
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => _validasiAngka(v, 'Jumlah'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _beratC,
                        decoration: const InputDecoration(
                          labelText: 'Berat (kg)',
                          hintText: '2.5',
                          prefixIcon: Icon(Icons.scale_outlined),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*[\.,]?\d*'),
                          ),
                        ],
                        validator: _validasiBerat,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            _kartuBagian(
              ikon: Icons.event_available_outlined,
              judul: 'Jadwal Keberangkatan',
              anak: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pilihTanggal,
                    icon: const Icon(Icons.calendar_today_rounded),
                    label: Text(
                      'Tanggal Kirim: ${formatTanggalSingkat(_tanggalKirim)}',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Warna.rambu,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _simpan,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Simpan Pengiriman'),
            ),
          ],
        ),
      ),
    );
  }
}

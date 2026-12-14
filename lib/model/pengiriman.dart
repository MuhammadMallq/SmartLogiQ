import 'dart:convert';
import 'dart:typed_data';

import 'barang.dart';
import 'gudang.dart';
import 'pelanggan.dart';

class Pengiriman {
  final String resi;
  final Gudang asal;
  final String kotaTujuan;
  final Barang barang;
  final int jumlah;
  final DateTime tanggalKirim;
  final Pelanggan? pelanggan;
  String _status;

  // Modul 10 Tugas 2: Pencatatan koordinat saat status diubah menjadi Diterima
  double? latitudeDiterima;
  double? longitudeDiterima;
  double? ketelitianDiterima;
  DateTime? waktuDiterima;

  // Modul 10 Tugas 3: Foto bukti serah terima barang
  Uint8List? fotoBuktiBytes;
  String? namaFotoBukti;

  Pengiriman({
    required this.resi,
    required this.asal,
    required this.kotaTujuan,
    required this.barang,
    required this.jumlah,
    required this.tanggalKirim,
    this.pelanggan,
    String status = 'Draft',
    this.latitudeDiterima,
    this.longitudeDiterima,
    this.ketelitianDiterima,
    this.waktuDiterima,
    this.fotoBuktiBytes,
    this.namaFotoBukti,
  }) : _status = status;

  /// Konstruktor bernama untuk pengiriman yang baru didaftarkan hari ini.
  Pengiriman.baru({
    required this.resi,
    required this.asal,
    required this.kotaTujuan,
    required this.barang,
    required this.jumlah,
    this.pelanggan,
  }) : tanggalKirim = DateTime.now(),
       _status = 'Menunggu Pickup';

  String get status => _status;
  double get nilaiBarang => barang.nilaiTotal(jumlah);

  void ubahStatus(String statusBaru) {
    const urutan = [
      'Draft',
      'Menunggu Pickup',
      'Dalam Perjalanan',
      'Tiba di Kota Tujuan',
      'Diterima',
    ];
    if (!urutan.contains(statusBaru)) {
      throw ArgumentError('Status $statusBaru tidak dikenal');
    }
    if (urutan.indexOf(statusBaru) < urutan.indexOf(_status)) {
      throw StateError(
        'Status tidak dapat mundur dari $_status ke $statusBaru',
      );
    }
    _status = statusBaru;
  }

  /// Modul 10 Tugas 2: Menandai pengiriman diterima beserta koordinat lokasi
  void catatDiterima({
    required double latitude,
    required double longitude,
    required double ketelitian,
  }) {
    ubahStatus('Diterima');
    latitudeDiterima = latitude;
    longitudeDiterima = longitude;
    ketelitianDiterima = ketelitian;
    waktuDiterima = DateTime.now();
  }

  /// Serialisasi ke Map untuk penyimpanan lokal Sembast
  Map<String, Object?> toMap() => {
    'resi': resi,
    'asal': {
      'kode': asal.kode,
      'nama': asal.nama,
      'kota': asal.kota,
      'kapasitas': asal.kapasitas,
    },
    'kotaTujuan': kotaTujuan,
    'barang': {
      'kode': barang.kode,
      'nama': barang.nama,
      'hargaSatuan': barang.hargaSatuan,
      'jumlah': barang.jumlah,
      'satuan': barang.satuan,
      'beratKg': barang.beratKg,
    },
    'jumlah': jumlah,
    'tanggalKirim': tanggalKirim.toIso8601String(),
    if (pelanggan != null)
      'pelanggan': {
        'kode': pelanggan!.kode,
        'nama': pelanggan!.nama,
        'telepon': pelanggan!.telepon,
        'alamat': pelanggan!.alamat,
      },
    'status': _status,
    'latitudeDiterima': latitudeDiterima,
    'longitudeDiterima': longitudeDiterima,
    'ketelitianDiterima': ketelitianDiterima,
    'waktuDiterima': waktuDiterima?.toIso8601String(),
    'fotoBuktiBase64': fotoBuktiBytes != null
        ? base64Encode(fotoBuktiBytes!)
        : null,
    'namaFotoBukti': namaFotoBukti,
  };

  /// Deserialisasi dari Map penyimpanan lokal Sembast
  factory Pengiriman.fromMap(Map<String, Object?> map) {
    final asalMap = Map<String, Object?>.from(map['asal'] as Map);
    final barangMap = Map<String, Object?>.from(map['barang'] as Map);
    final plgRaw = map['pelanggan'];
    final Pelanggan? plg = plgRaw is Map
        ? Pelanggan(
            kode: plgRaw['kode'] as String,
            nama: plgRaw['nama'] as String,
            telepon: plgRaw['telepon'] as String,
            alamat: plgRaw['alamat'] as String,
          )
        : null;
    final fotoB64 = map['fotoBuktiBase64'] as String?;
    final waktuStr = map['waktuDiterima'] as String?;

    return Pengiriman(
      resi: map['resi'] as String,
      asal: Gudang(
        kode: asalMap['kode'] as String,
        nama: asalMap['nama'] as String,
        kota: asalMap['kota'] as String,
        kapasitas: (asalMap['kapasitas'] as num?)?.toInt() ?? 1000,
      ),
      kotaTujuan: map['kotaTujuan'] as String,
      barang: Barang(
        kode: barangMap['kode'] as String,
        nama: barangMap['nama'] as String,
        hargaSatuan: (barangMap['hargaSatuan'] as num).toDouble(),
        jumlah: (barangMap['jumlah'] as num?)?.toInt() ?? 1,
        satuan: (barangMap['satuan'] as String?) ?? 'pcs',
        beratKg: (barangMap['beratKg'] as num?)?.toDouble() ?? 0,
      ),
      jumlah: (map['jumlah'] as num).toInt(),
      tanggalKirim: DateTime.parse(map['tanggalKirim'] as String),
      pelanggan: plg,
      status: (map['status'] as String?) ?? 'Draft',
      latitudeDiterima: (map['latitudeDiterima'] as num?)?.toDouble(),
      longitudeDiterima: (map['longitudeDiterima'] as num?)?.toDouble(),
      ketelitianDiterima: (map['ketelitianDiterima'] as num?)?.toDouble(),
      waktuDiterima: waktuStr != null ? DateTime.parse(waktuStr) : null,
      fotoBuktiBytes: fotoB64 != null ? base64Decode(fotoB64) : null,
      namaFotoBukti: map['namaFotoBukti'] as String?,
    );
  }

  @override
  String toString() {
    final infoPelanggan = pelanggan != null
        ? ' | Pelanggan: ${pelanggan!.nama}'
        : '';
    return '$resi | ${barang.nama} x$jumlah | ${asal.kota} -> $kotaTujuan$infoPelanggan | $_status';
  }
}

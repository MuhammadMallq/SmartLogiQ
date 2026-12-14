import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartlogiq/data/layanan_lokasi.dart';
import 'package:smartlogiq/model/barang.dart';
import 'package:smartlogiq/model/gudang.dart';
import 'package:smartlogiq/model/pengiriman.dart';

void main() {
  group('Pengujian Modul 10 (Fitur Perangkat)', () {
    test('Exception LokasiDitolak mengembalikan pesan informatif', () {
      final err = LokasiDitolak(
        'Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.',
      );
      expect(
        err.toString(),
        'Izin lokasi ditolak. Fitur pelacakan tidak dapat digunakan.',
      );
    });

    test(
      'Pengiriman.catatDiterima memperbarui status dan menyimpan koordinat',
      () {
        final gudang = Gudang(
          kode: 'GD-BDG',
          nama: 'Gudang Utama Bandung',
          kota: 'Bandung',
        );
        final barang = Barang(
          kode: 'B-1024',
          nama: 'Sepatu Lari Pria',
          hargaSatuan: 450000,
        );
        final pengiriman = Pengiriman(
          resi: 'SLG-2026-0001',
          asal: gudang,
          kotaTujuan: 'Surabaya',
          barang: barang,
          jumlah: 10,
          tanggalKirim: DateTime(2026, 12, 2),
          status: 'Dalam Perjalanan',
        );

        pengiriman.catatDiterima(
          latitude: -6.8842,
          longitude: 107.5731,
          ketelitian: 15.0,
        );

        expect(pengiriman.status, 'Diterima');
        expect(pengiriman.latitudeDiterima, -6.8842);
        expect(pengiriman.longitudeDiterima, 107.5731);
        expect(pengiriman.ketelitianDiterima, 15.0);
        expect(pengiriman.waktuDiterima, isNotNull);
      },
    );

    test('Pengiriman menyimpan bytes foto bukti serah terima', () {
      final gudang = Gudang(
        kode: 'GD-BDG',
        nama: 'Gudang Utama Bandung',
        kota: 'Bandung',
      );
      final barang = Barang(
        kode: 'B-2048',
        nama: 'Kaos Katun',
        hargaSatuan: 85000,
      );
      final pengiriman = Pengiriman.baru(
        resi: 'SLG-2026-0099',
        asal: gudang,
        kotaTujuan: 'Jakarta',
        barang: barang,
        jumlah: 5,
      );

      final contohBytes = Uint8List.fromList([137, 80, 78, 71]);
      pengiriman.fotoBuktiBytes = contohBytes;
      pengiriman.namaFotoBukti = 'bukti_slg_0099.png';

      expect(pengiriman.fotoBuktiBytes, contohBytes);
      expect(pengiriman.namaFotoBukti, 'bukti_slg_0099.png');
    });

    test(
      'Serialisasi toMap dan fromMap menjaga status, koordinat, dan foto bukti',
      () {
        final gudang = Gudang(
          kode: 'GD-BDG',
          nama: 'Gudang Utama Bandung',
          kota: 'Bandung',
        );
        final barang = Barang(
          kode: 'B-1024',
          nama: 'Sepatu Lari Pria',
          hargaSatuan: 450000,
        );
        final awal = Pengiriman(
          resi: 'SLG-2026-0001',
          asal: gudang,
          kotaTujuan: 'Surabaya',
          barang: barang,
          jumlah: 10,
          tanggalKirim: DateTime(2026, 12, 2),
          status: 'Dalam Perjalanan',
        );
        awal.catatDiterima(
          latitude: -6.873321,
          longitude: 107.575546,
          ketelitian: 35.0,
        );
        awal.fotoBuktiBytes = Uint8List.fromList([137, 80, 78, 71]);
        awal.namaFotoBukti = 'bukti.png';

        final hasil = Pengiriman.fromMap(awal.toMap());

        expect(hasil.resi, 'SLG-2026-0001');
        expect(hasil.status, 'Diterima');
        expect(hasil.latitudeDiterima, -6.873321);
        expect(hasil.longitudeDiterima, 107.575546);
        expect(hasil.ketelitianDiterima, 35.0);
        expect(hasil.fotoBuktiBytes, Uint8List.fromList([137, 80, 78, 71]));
        expect(hasil.namaFotoBukti, 'bukti.png');
      },
    );
  });
}

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

import '../model/stok.dart';
import 'antrean_sinkron.dart';

class StokRepository {
  static final StokRepository instance = StokRepository._();
  StokRepository._();
  Database? _db;
  final _store = intMapStoreFactory.store('stok');
  final _antrean = AntreanSinkron();

  /// Dipanggil setelah data berubah, dipakai untuk memicu sinkronisasi
  void Function()? setelahBerubah;

  Future<Database> get database => _database;

  Future<Database> get _database async {
    if (_db != null) return _db!;
    if (kIsWeb) {
      _db = await databaseFactoryWeb.openDatabase('smartlogiq.db');
    } else {
      final dir = await getApplicationDocumentsDirectory();
      _db = await databaseFactoryIo.openDatabase('${dir.path}/smartlogiq.db');
    }
    return _db!;
  }

  /// CREATE (data dan antrean ditulis dalam satu transaksi)
  Future<int> simpan(Stok stok) async {
    final db = await _database;
    final id = await db.transaction((txn) async {
      final id = await _store.add(txn, stok.toMap());
      await _antrean.tambah(txn, 'tambah', {'id': id, ...stok.toMap()});
      return id;
    });
    setelahBerubah?.call();
    return id;
  }

  /// READ - seluruh data, diurutkan berdasarkan nama barang (dengan filter pencarian)
  Future<List<Stok>> ambilSemua({String? kodeGudang, String? kataKunci}) async {
    final db = await _database;
    final List<Filter> filters = [];

    if (kodeGudang != null && kodeGudang.isNotEmpty) {
      filters.add(Filter.equals('kodeGudang', kodeGudang));
    }

    // Tugas 2: Pencarian nama barang menggunakan Filter.matchesRegExp
    if (kataKunci != null && kataKunci.trim().isNotEmpty) {
      filters.add(
        Filter.matchesRegExp(
          'namaBarang',
          RegExp(RegExp.escape(kataKunci.trim()), caseSensitive: false),
        ),
      );
    }

    final finder = Finder(
      filter: filters.isEmpty
          ? null
          : (filters.length == 1 ? filters.first : Filter.and(filters)),
      sortOrders: [SortOrder('namaBarang')],
    );
    final rekaman = await _store.find(db, finder: finder);
    return rekaman.map((r) => Stok.fromMap(r.key, r.value)).toList();
  }

  /// PENCARIAN nama barang menggunakan Filter.matchesRegExp (Tugas 2)
  Future<List<Stok>> cari(String kataKunci, {String? kodeGudang}) async {
    return ambilSemua(kodeGudang: kodeGudang, kataKunci: kataKunci);
  }

  /// READ - satu data
  Future<Stok?> ambilSatu(int id) async {
    final db = await _database;
    final nilai = await _store.record(id).get(db);
    return nilai == null ? null : Stok.fromMap(id, nilai);
  }

  /// UPDATE
  Future<void> perbarui(Stok stok) async {
    if (stok.id == null) {
      throw ArgumentError('Data tanpa id tidak dapat diperbarui');
    }
    final db = await _database;
    await db.transaction((txn) async {
      await _store.record(stok.id!).update(txn, stok.toMap());
      await _antrean.tambah(txn, 'ubah', {'id': stok.id, ...stok.toMap()});
    });
    setelahBerubah?.call();
  }

  /// DELETE
  Future<void> hapus(int id) async {
    final db = await _database;
    await db.transaction((txn) async {
      await _store.record(id).delete(txn);
      await _antrean.tambah(txn, 'hapus', {'id': id});
    });
    setelahBerubah?.call();
  }

  Future<int> totalStokGudang(String kodeGudang) async {
    final daftar = await ambilSemua(kodeGudang: kodeGudang);
    return daftar.fold<int>(0, (a, s) => a + s.jumlah);
  }

  Future<void> kosongkan() async {
    final db = await _database;
    await db.transaction((txn) async {
      await _store.delete(txn);
      await _antrean.tambah(txn, 'kosongkan', {});
    });
    setelahBerubah?.call();
  }

  /// Modul 10 Tugas 1: Menambah 1 unit stok pada gudang aktif dari hasil pindai kode barang.
  /// Format kode mendukung `KODE;Nama Barang` (contoh: `B-1024;Sepatu Lari Pria`) atau kode tunggal.
  Future<Stok> tambahSatuDariPindai(
    String kodeAtauBaris,
    String kodeGudang,
  ) async {
    final bagian = kodeAtauBaris.split(';');
    final kodeBarang = bagian[0].trim().toUpperCase();
    if (kodeBarang.isEmpty) {
      throw ArgumentError('Kode barang hasil pindai kosong');
    }
    final namaBarang = bagian.length > 1 && bagian[1].trim().isNotEmpty
        ? bagian[1].trim()
        : 'Barang $kodeBarang';

    final daftar = await ambilSemua(kodeGudang: kodeGudang);
    for (final item in daftar) {
      if (item.kodeBarang.toUpperCase() == kodeBarang) {
        final diperbarui = item.salinDengan(jumlah: item.jumlah + 1);
        await perbarui(diperbarui);
        return diperbarui;
      }
    }

    final stokBaru = Stok(
      kodeBarang: kodeBarang,
      namaBarang: namaBarang,
      kodeGudang: kodeGudang,
      jumlah: 1,
      diperbaruiPada: DateTime.now(),
    );
    final idBaru = await simpan(stokBaru);
    return Stok(
      id: idBaru,
      kodeBarang: stokBaru.kodeBarang,
      namaBarang: stokBaru.namaBarang,
      kodeGudang: stokBaru.kodeGudang,
      jumlah: stokBaru.jumlah,
      diperbaruiPada: stokBaru.diperbaruiPada,
    );
  }
}

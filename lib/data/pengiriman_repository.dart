import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';
import 'package:sembast_web/sembast_web.dart';

import '../model/pengiriman.dart';

/// Repositori penyimpanan lokal Sembast agar status, koordinat, dan foto bukti pengiriman tetap tersimpan saat refresh
class PengirimanRepository {
  static final PengirimanRepository instance = PengirimanRepository._();
  PengirimanRepository._();

  Database? _db;
  final _store = stringMapStoreFactory.store('pengiriman_lokal');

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

  Future<List<Pengiriman>> ambilSemua() async {
    final db = await _database;
    final rekaman = await _store.find(db);
    return rekaman.map((r) => Pengiriman.fromMap(r.value)).toList();
  }

  Future<void> simpan(Pengiriman p) async {
    final db = await _database;
    await _store.record(p.resi).put(db, p.toMap());
  }

  Future<void> simpanSemua(List<Pengiriman> daftar) async {
    final db = await _database;
    await _store.delete(db);
    for (final p in daftar) {
      await _store.record(p.resi).put(db, p.toMap());
    }
  }

  Future<void> hapus(String resi) async {
    final db = await _database;
    await _store.record(resi).delete(db);
  }
}

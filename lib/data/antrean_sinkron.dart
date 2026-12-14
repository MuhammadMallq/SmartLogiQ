import 'package:sembast/sembast.dart';

/// Antrean perubahan yang belum terkirim ke server (sync queue)
class AntreanSinkron {
  final _store = intMapStoreFactory.store('antrean_sinkron');

  Future<void> tambah(
    DatabaseClient db,
    String aksi,
    Map<String, Object?> data,
  ) async {
    await _store.add(db, {
      'aksi': aksi,
      'data': data,
      'dibuatPada': DateTime.now().toIso8601String(),
    });
  }

  /// Urut dari yang paling lama
  Future<List<RecordSnapshot<int, Map<String, Object?>>>> semua(
    DatabaseClient db,
  ) {
    return _store.find(db, finder: Finder(sortOrders: [SortOrder(Field.key)]));
  }

  Future<void> hapus(DatabaseClient db, int key) async {
    await _store.record(key).delete(db);
  }

  Future<int> jumlah(DatabaseClient db) => _store.count(db);
}

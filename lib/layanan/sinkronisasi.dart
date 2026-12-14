import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sembast/sembast.dart';

import '../data/antrean_sinkron.dart';
import '../data/stok_repository.dart';

/// Mengirim antrean lokal ke server. Jika gagal, data tetap di antrean.
class LayananSinkron {
  LayananSinkron({required this.bukaDb, http.Client? client})
    : _client = client ?? http.Client();

  static final LayananSinkron instance = LayananSinkron(
    bukaDb: () => StokRepository.instance.database,
  );

  // Server tiruan untuk praktikum: menerima POST tetapi tidak menyimpannya
  static final _url = Uri.parse('https://jsonplaceholder.typicode.com/posts');

  final Future<Database> Function() bukaDb;
  final http.Client _client;
  final _antrean = AntreanSinkron();
  final ValueNotifier<int> menunggu = ValueNotifier<int>(0);
  Future<void>? _berjalan;
  Timer? _timer;

  void mulaiBerkala() {
    sinkronkan();
    _timer ??= Timer.periodic(const Duration(seconds: 20), (_) => sinkronkan());
  }

  /// Panggilan bersamaan memakai proses yang sama agar tidak terkirim ganda
  Future<void> sinkronkan() =>
      _berjalan ??= _proses().whenComplete(() => _berjalan = null);

  Future<void> _proses() async {
    final db = await bukaDb();
    while (true) {
      final daftar = await _antrean.semua(db);
      menunggu.value = daftar.length;
      if (daftar.isEmpty) return;

      for (final item in daftar) {
        try {
          final res = await _client
              .post(
                _url,
                headers: {'Content-Type': 'application/json; charset=UTF-8'},
                body: jsonEncode(item.value),
              )
              .timeout(const Duration(seconds: 12));
          if (res.statusCode < 200 || res.statusCode >= 300) return;
        } catch (e) {
          // Offline atau dead zone: dicoba lagi pada putaran berikutnya
          return;
        }
        await _antrean.hapus(db, item.key);
        menunggu.value = await _antrean.jumlah(db);
      }
    }
  }
}

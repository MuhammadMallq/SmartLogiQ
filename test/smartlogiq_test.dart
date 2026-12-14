import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:smartlogiq/data/antrean_sinkron.dart';
import 'package:smartlogiq/layanan/sinkronisasi.dart';
import 'package:smartlogiq/model/stok.dart';

void main() {
  test('Stok kritis jika di bawah batas minimum', () {
    Stok buat(int jumlah) => Stok(
      kodeBarang: 'B-1',
      namaBarang: 'Kardus',
      kodeGudang: 'GD-BDG',
      jumlah: jumlah,
      stokMinimum: 5,
      diperbaruiPada: DateTime(2026, 12, 14),
    );
    expect(buat(4).kritis, isTrue);
    expect(buat(5).kritis, isFalse);
  });

  test('Antrean bertahan saat offline dan terkirim saat online', () async {
    final db = await newDatabaseFactoryMemory().openDatabase('uji.db');
    final antrean = AntreanSinkron();
    await antrean.tambah(db, 'tambah', {'id': 1});

    final offline = LayananSinkron(
      bukaDb: () async => db,
      client: MockClient((_) async => throw http.ClientException('offline')),
    );
    await offline.sinkronkan();
    expect(await antrean.jumlah(db), 1);

    final online = LayananSinkron(
      bukaDb: () async => db,
      client: MockClient((_) async => http.Response('{}', 201)),
    );
    await online.sinkronkan();
    expect(await antrean.jumlah(db), 0);
  });
}

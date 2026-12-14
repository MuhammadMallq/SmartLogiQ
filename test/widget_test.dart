import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:smartlogiq/main.dart';

void main() {
  testWidgets('Beranda tampil dan navigasi ke Pengiriman', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SmartLogiqApp());
    await tester.pump();

    expect(find.text('Perlu restok'), findsOneWidget);
    expect(find.text('Pindai barang masuk'), findsOneWidget);

    await tester.tap(find.text('Pengiriman'));
    await tester.pump();

    expect(find.text('Daftar Pengiriman'), findsOneWidget);
    expect(find.text('Total Kirim'), findsOneWidget);
    expect(find.text('Total Nilai'), findsOneWidget);
  });
}

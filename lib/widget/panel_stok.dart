import 'package:flutter/material.dart';

import '../layanan/sinkronisasi.dart';
import '../model/stok.dart';
import '../tema.dart';

/// Status antrean sinkronisasi bergaya bilah status operasional gudang
class StatusSinkron extends StatelessWidget {
  final LayananSinkron layanan;
  const StatusSinkron({super.key, required this.layanan});

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final gelap = Theme.of(context).brightness == Brightness.dark;

    return ValueListenableBuilder<int>(
      valueListenable: layanan.menunggu,
      builder: (context, n, _) {
        final sinkron = n == 0;
        final warnaAksen = sinkron ? Warna.aman : Warna.peringatan;
        final latar = sinkron
            ? warnaAksen.withValues(alpha: gelap ? 0.16 : 0.1)
            : warnaAksen.withValues(alpha: gelap ? 0.2 : 0.14);

        return Container(
          margin: const EdgeInsets.fromLTRB(14, 10, 14, 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: latar,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: warnaAksen.withValues(alpha: gelap ? 0.45 : 0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: warnaAksen.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  sinkron ? Icons.cloud_done_rounded : Icons.sync_problem_rounded,
                  size: 18,
                  color: warnaAksen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sinkron ? 'Data Tersinkron' : 'Antrean Sinkronisasi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: sinkron ? warnaAksen : skema.onSurface,
                      ),
                    ),
                    Text(
                      sinkron
                          ? 'Tidak ada antrean sinkronisasi'
                          : '$n perubahan tersimpan lokal, menunggu dikirim',
                      style: TextStyle(
                        fontSize: 12,
                        color: skema.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (!sinkron)
                FilledButton.tonal(
                  onPressed: layanan.sinkronkan,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: warnaAksen.withValues(alpha: 0.2),
                    foregroundColor: gelap ? Colors.amber.shade200 : Colors.brown.shade900,
                  ),
                  child: const Text('Sinkronkan', style: TextStyle(fontSize: 12)),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Dashboard ringkas: unit, variasi, dan stok kritis tiap gudang
class RingkasanGudang extends StatelessWidget {
  final List<Stok> daftar;
  final String? gudangAktif;
  final ValueChanged<String>? onPilihGudang;

  const RingkasanGudang({
    super.key,
    required this.daftar,
    this.gudangAktif,
    this.onPilihGudang,
  });

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: InfoGudang.daftar.map((info) {
          final isi = daftar.where((s) => s.kodeGudang == info.kode);
          final unit = isi.fold<int>(0, (a, s) => a + s.jumlah);
          final kritis = isi.where((s) => s.kritis).length;
          final aktif = gudangAktif == info.kode;

          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: info.kode == InfoGudang.daftar.last.kode ? 0 : 8,
              ),
              child: Card(
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: aktif ? Warna.rambu : Warna.garis(context),
                    width: aktif ? 1.8 : 1,
                  ),
                ),
                child: InkWell(
                  onTap: onPilihGudang == null
                      ? null
                      : () => onPilihGudang!(info.kode),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: aktif
                                    ? Warna.rambu.withValues(alpha: 0.22)
                                    : skema.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                info.kode,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: aktif
                                      ? (Theme.of(context).brightness ==
                                              Brightness.dark
                                          ? Warna.rambu
                                          : Warna.baja)
                                      : skema.onSurfaceVariant,
                                ),
                              ),
                            ),
                            if (aktif)
                              const Icon(
                                Icons.check_circle,
                                size: 14,
                                color: Warna.rambu,
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          info.kota,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$unit unit',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '${isi.length} jenis',
                          style: TextStyle(
                            fontSize: 11,
                            color: skema.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: (kritis > 0 ? skema.error : Warna.aman)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            kritis > 0 ? '$kritis kritis' : 'Aman',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: kritis > 0 ? skema.error : Warna.aman,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

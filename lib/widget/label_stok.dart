import 'package:flutter/material.dart';

import '../model/stok.dart';
import '../tema.dart';

/// Kartu barang bergaya label rak gudang: badge SKU, bar kapasitas minimum, dan tombol stepper taktil.
class LabelStok extends StatelessWidget {
  final Stok stok;
  final VoidCallback onKurang;
  final VoidCallback onTambah;
  final VoidCallback onHapus;

  const LabelStok({
    super.key,
    required this.stok,
    required this.onKurang,
    required this.onTambah,
    required this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final warna = stok.kritis ? skema.error : Warna.aman;
    final targetAman = stok.stokMinimum <= 0 ? 10 : stok.stokMinimum * 2;
    final rasio = (stok.jumlah / targetAman).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: warna, width: 6)),
          ),
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: skema.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'SKU: ${stok.kodeBarang}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: skema.onSurface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          stok.kritis
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_rounded,
                          size: 12,
                          color: warna,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          stok.kritis ? 'Stok menipis' : 'Stok aman',
                          style: TextStyle(
                            fontSize: 11,
                            color: warna,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: onHapus,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: skema.onSurfaceVariant,
                    ),
                    tooltip: 'Hapus barang',
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                stok.namaBarang,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Batas minimum: ${stok.stokMinimum} unit',
                          style: TextStyle(
                            fontSize: 12,
                            color: skema.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: rasio,
                            minHeight: 7,
                            backgroundColor: warna.withValues(alpha: 0.14),
                            color: warna,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: skema.surfaceContainerHighest.withValues(
                        alpha: 0.5,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Warna.garis(context)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton.outlined(
                          onPressed: stok.jumlah > 0 ? onKurang : null,
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          tooltip: 'Kurangi',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(36, 36),
                            padding: EdgeInsets.zero,
                            side: BorderSide.none,
                          ),
                        ),
                        SizedBox(
                          width: 52,
                          child: Text(
                            '${stok.jumlah}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        IconButton.filled(
                          onPressed: onTambah,
                          icon: const Icon(Icons.add_rounded, size: 18),
                          tooltip: 'Tambah',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(36, 36),
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

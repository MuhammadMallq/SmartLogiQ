import 'package:flutter/material.dart';

import '../model/pengiriman.dart';
import '../tema.dart';

class KartuPengiriman extends StatelessWidget {
  final Pengiriman pengiriman;
  final VoidCallback onTap;

  const KartuPengiriman({
    super.key,
    required this.pengiriman,
    required this.onTap,
  });

  Color _warnaStatus(BuildContext context) {
    switch (pengiriman.status) {
      case 'Diterima':
        return Warna.aman;
      case 'Dalam Perjalanan':
        return Warna.peringatan;
      default:
        return Warna.info;
    }
  }

  IconData _ikonStatus() {
    switch (pengiriman.status) {
      case 'Diterima':
        return Icons.verified_rounded;
      case 'Dalam Perjalanan':
        return Icons.local_shipping_rounded;
      default:
        return Icons.schedule_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final warna = _warnaStatus(context);
    final punyaGps =
        pengiriman.latitudeDiterima != null &&
        pengiriman.longitudeDiterima != null;
    final punyaFoto = pengiriman.fotoBuktiBytes != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Baris atas: nomor resi dan lencana status
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: skema.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.receipt_long_rounded,
                            size: 13,
                            color: skema.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            pengiriman.resi,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: warna.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(_ikonStatus(), size: 13, color: warna),
                          const SizedBox(width: 5),
                          Text(
                            pengiriman.status,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: warna,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Informasi barang dan nilai pengiriman
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${pengiriman.barang.nama} × ${pengiriman.jumlah}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatRupiah(pengiriman.nilaiBarang),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: skema.primary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Jalur rute pengiriman
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: skema.surfaceContainerHighest.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.trip_origin_rounded,
                        size: 13,
                        color: Warna.info,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        pengiriman.asal.kota,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: Warna.garis(context),
                                  thickness: 1.5,
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: skema.onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: Warna.rambu,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        pengiriman.kotaTujuan,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Metadata tanggal & bukti lapangan
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: skema.onSurfaceVariant,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      formatTanggalSingkat(pengiriman.tanggalKirim),
                      style: TextStyle(
                        fontSize: 11,
                        color: skema.onSurfaceVariant,
                      ),
                    ),
                    const Spacer(),
                    if (punyaGps) ...[
                      Icon(
                        Icons.gps_fixed_rounded,
                        size: 13,
                        color: Warna.aman,
                      ),
                      const SizedBox(width: 3),
                      const Text(
                        'GPS',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Warna.aman,
                        ),
                      ),
                    ],
                    if (punyaGps && punyaFoto) const SizedBox(width: 8),
                    if (punyaFoto) ...[
                      Icon(
                        Icons.photo_camera_outlined,
                        size: 13,
                        color: skema.primary,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        'Foto',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: skema.primary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

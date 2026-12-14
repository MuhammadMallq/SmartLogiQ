import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../data/layanan_lokasi.dart';
import '../model/pengiriman.dart';
import '../tema.dart';

class PetaArmadaPage extends StatefulWidget {
  final List<Pengiriman> daftarPengiriman;

  const PetaArmadaPage({super.key, this.daftarPengiriman = const []});

  @override
  State<PetaArmadaPage> createState() => _PetaArmadaPageState();
}

class _PetaArmadaPageState extends State<PetaArmadaPage> {
  final _layanan = LayananLokasi();
  final _peta = MapController();

  // Titik acuan: Gudang Utama Bandung
  static const _gudang = LatLng(-6.8842, 107.5731);

  LatLng? _posisiSaya;
  String? _pesanError;
  double? _ketelitian;
  bool _sedangMemuat = false;

  List<Pengiriman> get _titikDiterima => widget.daftarPengiriman
      .where(
        (p) =>
            p.status == 'Diterima' &&
            p.latitudeDiterima != null &&
            p.longitudeDiterima != null,
      )
      .toList();

  Future<void> _bacaPosisi() async {
    setState(() {
      _pesanError = null;
      _sedangMemuat = true;
    });
    try {
      final Position p = await _layanan.posisiSekarang();
      final titik = LatLng(p.latitude, p.longitude);
      if (!mounted) return;
      setState(() {
        _posisiSaya = titik;
        _ketelitian = p.accuracy;
        _sedangMemuat = false;
      });
      _peta.move(titik, 14);
    } on LokasiDitolak catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.pesan;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal membaca lokasi: $e';
        _sedangMemuat = false;
      });
    }
  }

  void _tampilkanInfoPenerimaan(Pengiriman p) {
    final lat = p.latitudeDiterima!;
    final lon = p.longitudeDiterima!;
    final ketelitian = p.ketelitianDiterima?.toStringAsFixed(0) ?? '-';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${p.resi} (${p.kotaTujuan}) • ${lat.toStringAsFixed(5)}, '
          '${lon.toStringAsFixed(5)} (±$ketelitian m)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;
    final jarak = _posisiSaya == null
        ? null
        : _layanan.jarakMeter(
            _gudang.latitude,
            _gudang.longitude,
            _posisiSaya!.latitude,
            _posisiSaya!.longitude,
          );
    final titikDiterima = _titikDiterima;

    return Scaffold(
      appBar: AppBar(title: const Text('Posisi Armada')),
      body: Column(
        children: [
          if (_pesanError != null)
            Container(
              width: double.infinity,
              color: skema.error.withValues(alpha: 0.12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: skema.error, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _pesanError!,
                      style: TextStyle(
                        color: skema.error,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (titikDiterima.isNotEmpty)
            Container(
              width: double.infinity,
              color: Warna.aman.withValues(alpha: 0.12),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: Warna.aman, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Titik serah terima tercatat: ${titikDiterima.length} pengiriman (ketuk penanda hijau untuk detail)',
                      style: const TextStyle(
                        color: Warna.aman,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _peta,
              options: MapOptions(
                initialCenter: titikDiterima.isNotEmpty
                    ? LatLng(
                        titikDiterima.first.latitudeDiterima!,
                        titikDiterima.first.longitudeDiterima!,
                      )
                    : _gudang,
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.ac.ulbi.smartlogiq',
                ),
                if (_posisiSaya != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_gudang, _posisiSaya!],
                        strokeWidth: 3.5,
                        color: Warna.info,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _gudang,
                      width: 44,
                      height: 44,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Warna.baja,
                          shape: BoxShape.circle,
                          border: Border.all(color: Warna.rambu, width: 2.5),
                        ),
                        child: const Icon(
                          Icons.warehouse_rounded,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (_posisiSaya != null)
                      Marker(
                        point: _posisiSaya!,
                        width: 44,
                        height: 44,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Warna.info,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: const Icon(
                            Icons.local_shipping_rounded,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    // Modul 10 Tugas 2: Penanda titik koordinat status Diterima
                    for (final p in titikDiterima)
                      Marker(
                        point: LatLng(
                          p.latitudeDiterima!,
                          p.longitudeDiterima!,
                        ),
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _tampilkanInfoPenerimaan(p),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Warna.aman,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.where_to_vote_rounded,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const RichAttributionWidget(
                  attributions: [
                    TextSourceAttribution('OpenStreetMap contributors'),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Warna.kartu(context),
              border: Border(top: BorderSide(color: Warna.garis(context))),
            ),
            child: Column(
              children: [
                if (_posisiSaya != null) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: skema.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Koordinat: ${_posisiSaya!.latitude.toStringAsFixed(6)}, '
                          '${_posisiSaya!.longitude.toStringAsFixed(6)}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              'Ketelitian: ${_ketelitian?.toStringAsFixed(0)} m',
                              style: TextStyle(
                                fontSize: 12,
                                color: skema.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(
                              'Jarak dari gudang: ${(jarak! / 1000).toStringAsFixed(2)} km',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Warna.info,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Warna.rambu,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: _sedangMemuat ? null : _bacaPosisi,
                    icon: _sedangMemuat
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location_rounded),
                    label: Text(
                      _sedangMemuat ? 'Membaca Lokasi...' : 'Baca Posisi Saya',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Warna.garis(context))),
          ),
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Text(
            'Muhammad Malik Nur - 714240062',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: skema.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}

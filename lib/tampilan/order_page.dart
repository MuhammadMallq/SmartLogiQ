import 'package:flutter/material.dart';

import '../data/order_api.dart';
import '../data/order_repository.dart';
import '../model/order.dart';
import '../tema.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _api = OrderApi();
  final _cache = OrderRepository.instance;
  late Future<List<Order>> _future;

  String? _pesanPeringatan;
  final TextEditingController _cariController = TextEditingController();
  String _kataKunci = '';

  @override
  void initState() {
    super.initState();
    _future = _ambilDenganCadangan();
  }

  @override
  void dispose() {
    _cariController.dispose();
    _api.tutup();
    super.dispose();
  }

  /// Kode Program 9.4: Pengambilan data dengan cadangan lokal Sembast
  Future<List<Order>> _ambilDenganCadangan() async {
    _pesanPeringatan = null;
    try {
      final daring = await _api.ambilDaftar();
      await _cache.simpanSemua(daring); // simpan salinan lokal
      return daring;
    } on GagalApi catch (e) {
      final lokal = await _cache.ambilSemua();
      if (lokal.isEmpty) rethrow;
      _pesanPeringatan = 'Menampilkan data tersimpan. $e';
      // Memicu rebuild agar banner peringatan kuning ditampilkan
      if (mounted) setState(() {});
      return lokal;
    }
  }

  Future<void> _muatUlang() async {
    setState(() {
      _future = _ambilDenganCadangan();
    });
  }

  Future<void> _kirimContoh() async {
    try {
      final hasil = await _api.kirimOrder(
        Order(
          idPelanggan: 7,
          judul: 'Order pengiriman Bandung - Surabaya',
          keterangan: '3 koli, berat total 42 kg, layanan reguler',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order terkirim dengan id ${hasil.id}'),
          backgroundColor: Warna.aman,
        ),
      );
      // Muat ulang daftar setelah mengirim
      _muatUlang();
    } on GagalApi catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: $e'),
          backgroundColor: Warna.bahaya,
        ),
      );
    }
  }

  /// Tugas Praktikum 2: Menguji metode PUT untuk memperbarui order
  Future<void> _dialogUbah(Order order) async {
    final judulC = TextEditingController(text: order.judul);
    final ketC = TextEditingController(text: order.keterangan);

    final diubah = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Perbarui Order #${order.id}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: judulC,
                decoration: const InputDecoration(labelText: 'Judul Order'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ketC,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Keterangan Order',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (diubah == true) {
      try {
        final orderBaru = order.copyWith(
          judul: judulC.text.trim(),
          keterangan: ketC.text.trim(),
        );
        final hasil = await _api.perbaruiOrder(orderBaru);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order #${hasil.id} berhasil diperbarui (HTTP 200)'),
            backgroundColor: Colors.teal.shade700,
          ),
        );
        _muatUlang();
      } on GagalApi catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal perbarui: $e'),
            backgroundColor: Warna.bahaya,
          ),
        );
      }
    }
  }

  /// Tugas Praktikum 2: Menguji metode DELETE untuk menghapus order
  Future<void> _konfirmasiHapus(Order order) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Order'),
        content: Text(
          'Yakin ingin menghapus Order #${order.id} - "${order.judul}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && order.id != null) {
      try {
        await _api.hapusOrder(order.id!);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order #${order.id} berhasil dihapus (HTTP 200)'),
            backgroundColor: Warna.bahaya,
          ),
        );
        _muatUlang();
      } on GagalApi catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal hapus: $e'),
            backgroundColor: Warna.bahaya,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final skema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order dari Layanan Web'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Muat Ulang',
            onPressed: _muatUlang,
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner peringatan bila menggunakan cadangan lokal (Modul 9 Bagian F)
          if (_pesanPeringatan != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: Warna.peringatan.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Warna.peringatan.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: Warna.peringatan,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _pesanPeringatan!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Tugas Praktikum 1: Fitur pencarian order berdasarkan kata kunci pada judul di sisi aplikasi
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: TextField(
              controller: _cariController,
              decoration: InputDecoration(
                hintText: 'Cari judul order...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _cariController.clear();
                          setState(() => _kataKunci = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
              ),
              onChanged: (val) {
                setState(() => _kataKunci = val);
              },
            ),
          ),

          // Tampilan daftar order menggunakan FutureBuilder (Kode Program 9.3)
          Expanded(
            child: FutureBuilder<List<Order>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            size: 56,
                            color: skema.outline,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${snapshot.error}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _muatUlang,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final semuaData = snapshot.data ?? [];

                // Filter kata kunci pada judul sisi aplikasi (Tugas Praktikum 1)
                final data = _kataKunci.trim().isEmpty
                    ? semuaData
                    : semuaData.where((o) {
                        return o.judul.toLowerCase().contains(
                          _kataKunci.trim().toLowerCase(),
                        );
                      }).toList();

                if (data.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _kataKunci.isNotEmpty
                              ? Icons.search_off_rounded
                              : Icons.inbox_outlined,
                          size: 48,
                          color: skema.outline,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _kataKunci.isNotEmpty
                              ? 'Tidak ada order yang cocok dengan "$_kataKunci"'
                              : 'Belum ada order yang tercatat',
                          style: TextStyle(color: skema.onSurfaceVariant),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _muatUlang,
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(14, 2, 14, 88),
                    itemCount: data.length,
                    itemBuilder: (context, i) {
                      final o = data[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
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
                                        'Order #${o.id ?? i + 1}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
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
                                        color: skema.primaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        'Plg ${o.idPelanggan}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: skema.onPrimaryContainer,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        size: 19,
                                      ),
                                      tooltip: 'Edit Order',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _dialogUbah(o),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_outline_rounded,
                                        size: 19,
                                        color: skema.error,
                                      ),
                                      tooltip: 'Hapus Order',
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _konfirmasiHapus(o),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  o.judul,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  o.keterangan,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: skema.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _kirimContoh,
        icon: const Icon(Icons.cloud_upload_rounded),
        label: const Text('Kirim Order'),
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

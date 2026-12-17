// screens/customer_rentals_screen.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/camera.dart';
import '../services/api_service.dart';
import '../utils/format.dart';

class CustomerRentalsScreen extends StatefulWidget {
  final VoidCallback onChanged;

  const CustomerRentalsScreen({
    super.key,
    required this.onChanged,
  });

  @override
  State<CustomerRentalsScreen> createState() =>
      _CustomerRentalsScreenState();
}

class _CustomerRentalsScreenState
    extends State<CustomerRentalsScreen> {
  String userName = 'Pelanggan';
  String filter = 'Semua';

  bool isLoading = true;
  bool isSubmitting = false;

  List<Map<String, dynamic>> rentals = [];
  List<Camera> cameras = [];

  final List<String> filters = [
    'Semua',
    'Menunggu Konfirmasi',
    'Dikonfirmasi',
    'Sedang Disewa',
    'Selesai',
    'Dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();

      final results = await Future.wait([
        ApiService.getPenyewaan(),
        ApiService.getCameras(),
      ]);

      if (!mounted) return;

      setState(() {
        userName = prefs.getString('profile_name') ?? 'Pelanggan';
        rentals = results[0] as List<Map<String, dynamic>>;
        cameras = results[1] as List<Camera>;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: ${cleanError(e)}'),
        ),
      );
    }
  }

  String cleanError(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  String apiDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  String statusLabel(dynamic status) {
    switch ((status ?? '').toString().toLowerCase()) {
      case 'menunggu':
        return 'Menunggu Konfirmasi';
      case 'dikonfirmasi':
        return 'Dikonfirmasi';
      case 'sedang_disewa':
        return 'Sedang Disewa';
      case 'selesai':
        return 'Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return (status ?? 'Tidak diketahui').toString();
    }
  }

  Color statusColor(dynamic status) {
    switch ((status ?? '').toString().toLowerCase()) {
      case 'menunggu':
        return Colors.orange;
      case 'dikonfirmasi':
        return Colors.blue;
      case 'sedang_disewa':
        return Colors.green;
      case 'selesai':
        return Colors.teal;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  List<Map<String, dynamic>> rentalDetails(
    Map<String, dynamic> rental,
  ) {
    final data =
        rental['detail_penyewaan'] ?? rental['detailPenyewaan'];

    if (data is! List) return [];

    return data
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  // Mengambil nominal dari kolom total_biaya.
  int rentalTotal(Map<String, dynamic> rental) {
    return (double.tryParse(
              (rental['total_biaya'] ??
                      rental['total_harga'] ??
                      rental['total'] ??
                      '0')
                  .toString(),
            ) ??
            0)
        .round();
  }

  Future<void> createRental() async {
    if (isSubmitting) return;

    if (cameras.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Katalog kamera belum tersedia.'),
        ),
      );
      return;
    }

    final phone = TextEditingController();

    DateTime start = DateTime.now();
    DateTime end = DateTime.now().add(
      const Duration(days: 1),
    );

    final Map<Camera, int> selected = {};

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final days = end.difference(start).inDays;
          final safeDays = days < 1 ? 1 : days;

          final total = selected.entries.fold<int>(
            0,
            (sum, entry) =>
                sum +
                entry.key.pricePerDay *
                    safeDays *
                    entry.value,
          );

          Future<void> chooseDate(bool isStart) async {
            final today = DateTime.now();

            final picked = await showDatePicker(
              context: context,
              initialDate: isStart ? start : end,
              firstDate: DateTime(
                today.year,
                today.month,
                today.day,
              ),
              lastDate: DateTime(2100),
            );

            if (picked == null) return;

            setDialogState(() {
              if (isStart) {
                start = picked;

                if (!end.isAfter(start)) {
                  end = start.add(
                    const Duration(days: 1),
                  );
                }
              } else {
                end = picked;

                if (!end.isAfter(start)) {
                  end = start.add(
                    const Duration(days: 1),
                  );
                }
              }
            });
          }

          return AlertDialog(
            title: const Text('Ajukan Penyewaan'),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama pelanggan',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Nomor HP',
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => chooseDate(true),
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        'Tanggal mulai: ${dateText(start)}',
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => chooseDate(false),
                      icon: const Icon(Icons.event),
                      label: Text(
                        'Tanggal kembali: ${dateText(end)}',
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Pilih Kamera',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...cameras
                        .where((camera) => camera.isAvailable)
                        .map((camera) {
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: selected.containsKey(camera),
                        title: Text(camera.name),
                        subtitle: Text(
                          '${rupiah(camera.pricePerDay)} / hari'
                          ' • Stok: ${camera.stok}',
                        ),
                        onChanged: (checked) {
                          setDialogState(() {
                            if (checked == true) {
                              selected[camera] = 1;
                            } else {
                              selected.remove(camera);
                            }
                          });
                        },
                      );
                    }),
                    const Divider(height: 24),
                    Text('Durasi: $safeDays hari'),
                    const SizedBox(height: 6),
                    Text(
                      'Total pengajuan: ${rupiah(total)}',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Pembayaran dilakukan setelah pengajuan '
                      'dikonfirmasi oleh Admin.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: selected.isNotEmpty &&
                        phone.text.trim().isNotEmpty
                    ? () {
                        Navigator.pop(
                          dialogContext,
                          {
                            'tanggal_mulai': start,
                            'tanggal_kembali': end,
                            'durasi': safeDays,
                            'selected': Map<Camera, int>.from(selected),
                            'nomor_hp': phone.text.trim(),
                          },
                        );
                      }
                    : null,
                child: const Text('Ajukan Sewa'),
              ),
            ],
          );
        },
      ),
    );

    phone.dispose();

    if (result == null || !mounted) return;

    await submitRental(result);
  }

  Future<void> submitRental(
    Map<String, dynamic> data,
  ) async {
    if (isSubmitting) return;

    setState(() {
      isSubmitting = true;
    });

    try {
      final DateTime start = data['tanggal_mulai'];
      final DateTime end = data['tanggal_kembali'];

      final int days = data['durasi'];
      final Map<Camera, int> selected =
          data['selected'] as Map<Camera, int>;

      final String phone = data['nomor_hp'].toString();

      final rentalResponse = await ApiService.createPenyewaan(
        tanggalSewa: apiDate(start),
        tanggalKembali: apiDate(end),
        catatan: 'Nomor HP pelanggan: $phone',
      );

      dynamic rentalData = rentalResponse['data'];

      if (rentalData is Map &&
          rentalData['penyewaan'] is Map) {
        rentalData = rentalData['penyewaan'];
      }

      if (rentalData is! Map) {
        throw Exception(
          'Data penyewaan dari server tidak sesuai.',
        );
      }

      final idSewa = rentalData['id_sewa'];

      if (idSewa == null) {
        throw Exception('ID penyewaan tidak ditemukan.');
      }

      for (final entry in selected.entries) {
        await ApiService.createDetailPenyewaan(
          idSewa: idSewa.toString(),
          idBarang: entry.key.id,
          jumlah: entry.value,
          durasiHari: days,
          kondisiKeluar: 'baik',
        );
      }

      await loadData();

      widget.onChanged();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pengajuan penyewaan berhasil disimpan ke database.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      await loadData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pengajuan belum berhasil: ${cleanError(e)}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSubmitting = false;
        });
      }
    }
  }

  void showDetail(Map<String, dynamic> rental) {
    final details = rentalDetails(rental);

    final id = rental['id_sewa']?.toString() ?? '-';
    final start = rental['tanggal_sewa']?.toString() ?? '-';
    final end = rental['tanggal_kembali']?.toString() ?? '-';

    final status = statusLabel(rental['status_sewa']);

    final customer = rental['pelanggan'];

    final customerName = customer is Map
        ? (customer['nama_pelanggan'] ?? userName).toString()
        : userName;

    final total = rentalTotal(rental);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Detail Penyewaan'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('ID Penyewaan: $id'),
                const SizedBox(height: 6),
                Text('Nama: $customerName'),
                const SizedBox(height: 6),
                Text('Tanggal mulai: $start'),
                const SizedBox(height: 6),
                Text('Tanggal kembali: $end'),
                const Divider(height: 24),
                const Text(
                  'Kamera yang diajukan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                if (details.isEmpty)
                  const Text(
                    'Belum ada detail kamera.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ...details.map((item) {
                  final barang = item['barang'];

                  final namaBarang = barang is Map
                      ? (barang['nama_barang'] ?? 'Kamera').toString()
                      : 'Kamera';

                  final harga = int.tryParse(
                        item['harga_per_hari']?.toString() ?? '0',
                      ) ??
                      0;

                  final jumlah = int.tryParse(
                        item['jumlah']?.toString() ?? '1',
                      ) ??
                      1;

                  final durasi = int.tryParse(
                        item['durasi_hari']?.toString() ?? '1',
                      ) ??
                      1;

                  final subtotal = int.tryParse(
                        item['subtotal']?.toString() ?? '0',
                      ) ??
                      0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          namaBarang,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Jumlah: $jumlah'),
                        Text(
                          '${rupiah(harga)} x $durasi hari',
                        ),
                        Text(
                          'Subtotal: ${rupiah(subtotal)}',
                        ),
                      ],
                    ),
                  );
                }),
                const Divider(),
                Text(
                  'Total: ${rupiah(total)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('Status: '),
                    Flexible(
                      child: Text(
                        status,
                        style: TextStyle(
                          color: statusColor(
                            rental['status_sewa'],
                          ),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (rental['catatan'] != null &&
                    rental['catatan'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Catatan: ${rental['catatan']}'),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredRentals = rentals.where((rental) {
      if (filter == 'Semua') return true;

      return statusLabel(rental['status_sewa']) == filter;
    }).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Penyewaan Saya',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Lihat dan pantau pengajuan penyewaan kamera kamu.',
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isSubmitting ? null : createRental,
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.add),
                label: Text(
                  isSubmitting
                      ? 'Mengirim Pengajuan...'
                      : 'Ajukan Penyewaan',
                ),
              ),
            ),
            const SizedBox(height: 18),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: filters.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: filter == item,
                      onSelected: (_) {
                        setState(() {
                          filter = item;
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : RefreshIndicator(
                      onRefresh: loadData,
                      child: filteredRentals.isEmpty
                          ? ListView(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 100),
                                Center(
                                  child: Text(
                                    'Belum ada pengajuan penyewaan.',
                                    style: TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              itemCount: filteredRentals.length,
                              itemBuilder: (context, index) {
                                final rental = filteredRentals[index];

                                final details = rentalDetails(rental);

                                final id = rental['id_sewa']
                                        ?.toString() ??
                                    '-';

                                final start = rental['tanggal_sewa']
                                        ?.toString() ??
                                    '-';

                                final status =
                                    rental['status_sewa'];

                                final total = rentalTotal(rental);

                                return Card(
                                  margin: const EdgeInsets.only(
                                    bottom: 10,
                                  ),
                                  child: ListTile(
                                    onTap: () => showDetail(rental),
                                    leading: const CircleAvatar(
                                      child: Icon(Icons.camera_alt),
                                    ),
                                    title: Text(
                                      'Penyewaan #$id',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 4),
                                        Text(
                                          '${details.length} jenis kamera',
                                        ),
                                        Text('Mulai: $start'),
                                        Text(
                                          'Total: ${rupiah(total)}',
                                        ),
                                        const SizedBox(height: 5),
                                        Text(
                                          statusLabel(status),
                                          style: TextStyle(
                                            color: statusColor(status),
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    isThreeLine: true,
                                    trailing: const Icon(
                                      Icons.chevron_right,
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
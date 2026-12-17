// screens/rentals_screen.dart

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../utils/format.dart';

class RentalsScreen extends StatefulWidget {
  final VoidCallback onChanged;

  const RentalsScreen({
    super.key,
    required this.onChanged,
  });

  @override
  State<RentalsScreen> createState() => _RentalsScreenState();
}

class _RentalsScreenState extends State<RentalsScreen> {
  String filter = 'Semua';

  bool isLoading = true;
  String? errorMessage;

  List<Map<String, dynamic>> rentals = [];

  bool isProcessingPayment = false;

  final List<String> filters = [
    'Semua',
    'Menunggu',
    'Dikonfirmasi',
    'Sedang Disewa',
    'Selesai',
    'Dibatalkan',
  ];

  // ==========================================
  // HELPER DATA
  // ==========================================

  String valueText(dynamic value, [String fallback = '-']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }

    return value.toString();
  }

  int numberValue(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.round();
    }

    final parsed = double.tryParse(
      value.toString().trim().replaceAll(',', ''),
    );

    return parsed?.round() ?? 0;
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  List<Map<String, dynamic>> asMapList(dynamic value) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String statusLabel(String status) {
    switch (status) {
      case 'menunggu':
        return 'Menunggu';
      case 'dikonfirmasi':
        return 'Dikonfirmasi';
      case 'sedang_disewa':
        return 'Sedang Disewa';
      case 'selesai':
        return 'Selesai';
      case 'dibatalkan':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  String filterStatus(String status) {
    switch (status) {
      case 'Menunggu':
        return 'menunggu';
      case 'Dikonfirmasi':
        return 'dikonfirmasi';
      case 'Sedang Disewa':
        return 'sedang_disewa';
      case 'Selesai':
        return 'selesai';
      case 'Dibatalkan':
        return 'dibatalkan';
      default:
        return '';
    }
  }

  Color statusColor(String status) {
    switch (status) {
      case 'menunggu':
        return Colors.orange;
      case 'dikonfirmasi':
        return Colors.blue;
      case 'sedang_disewa':
        return Colors.deepPurple;
      case 'selesai':
        return Colors.green;
      case 'dibatalkan':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  DateTime? parseDate(dynamic value) {
    if (value == null) return null;

    return DateTime.tryParse(value.toString());
  }

  String displayDate(dynamic value) {
    final date = parseDate(value);

    if (date == null) return '-';

    return dateText(date);
  }

  String rentalId(Map<String, dynamic> rental) {
    return valueText(rental['id_sewa']);
  }

  String rentalStatus(Map<String, dynamic> rental) {
    return valueText(
      rental['status_sewa'],
      'menunggu',
    ).toLowerCase();
  }

  Map<String, dynamic> customerData(
    Map<String, dynamic> rental,
  ) {
    return asMap(rental['pelanggan']);
  }

  List<Map<String, dynamic>> rentalItems(
    Map<String, dynamic> rental,
  ) {
    return asMapList(
      rental['detail_penyewaan'] ??
          rental['detailPenyewaan'],
    );
  }

  String customerName(Map<String, dynamic> rental) {
    final customer = customerData(rental);

    return valueText(
      customer['nama_pelanggan'],
      'Pelanggan',
    );
  }

  String customerPhone(Map<String, dynamic> rental) {
    final customer = customerData(rental);

    return valueText(
      customer['no_hp'] ??
          customer['nomor_hp'] ??
          customer['telepon'] ??
          customer['no_telepon'],
    );
  }

  String rentalStartDate(Map<String, dynamic> rental) {
    return displayDate(
      rental['tanggal_mulai'] ??
          rental['tanggal_sewa'] ??
          rental['tanggal_penyewaan'],
    );
  }

  String rentalEndDate(Map<String, dynamic> rental) {
    return displayDate(
      rental['tanggal_rencana_kembali'] ??
          rental['tanggal_kembali'] ??
          rental['tanggal_pengembalian'],
    );
  }

  String itemName(Map<String, dynamic> item) {
    final barang = asMap(item['barang']);

    return valueText(
      barang['nama_barang'],
      'Barang',
    );
  }

  int itemSubtotal(Map<String, dynamic> item) {
    return numberValue(item['subtotal']);
  }

  int rentalTotal(Map<String, dynamic> rental) {
    return numberValue(
      rental['total_biaya'] ??
          rental['total_harga'] ??
          rental['total'],
    );
  }

  // ==========================================
  // MEMUAT DATA DARI API
  // ==========================================

  @override
  void initState() {
    super.initState();
    loadRentals();
  }

  Future<void> loadRentals() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getPenyewaan();

      if (!mounted) return;

      setState(() {
        rentals = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
        isLoading = false;
      });
    }
  }

  // ==========================================
  // MENAMPILKAN PESAN
  // ==========================================

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : null,
      ),
    );
  }

  // ==========================================
  // KONFIRMASI PENYEWAAN
  // ==========================================

  Future<void> confirmRental(
    Map<String, dynamic> rental,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Konfirmasi Penyewaan'),
        content: Text(
          'Konfirmasi penyewaan dari ${customerName(rental)}?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Konfirmasi'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.updatePenyewaan(
        id: rentalId(rental),
        status: 'dikonfirmasi',
      );

      await loadRentals();
      widget.onChanged();

      showMessage('Penyewaan berhasil dikonfirmasi.');
    } catch (e) {
      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    }
  }

  // ==========================================
  // BATALKAN PENYEWAAN
  // ==========================================

  Future<void> cancelRental(
    Map<String, dynamic> rental,
  ) async {
    final status = rentalStatus(rental);

    if (status != 'menunggu' && status != 'dikonfirmasi') {
      showMessage(
        'Penyewaan dengan status ini tidak dapat dibatalkan.',
        error: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.warning_amber_rounded,
          color: Colors.red,
          size: 42,
        ),
        title: const Text('Batalkan Penyewaan?'),
        content: Text(
          'Apakah kamu yakin ingin membatalkan penyewaan '
          '#${rentalId(rental)} atas nama ${customerName(rental)}?\n\n'
          'Status penyewaan akan berubah menjadi Dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Kembali'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.updatePenyewaan(
        id: rentalId(rental),
        status: 'dibatalkan',
      );

      await loadRentals();
      widget.onChanged();

      showMessage('Penyewaan berhasil dibatalkan.');
    } catch (e) {
      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    }
  }

  // ==========================================
  // SERAHKAN BARANG
  // ==========================================

  Future<void> handoverRental(
    Map<String, dynamic> rental,
  ) async {
    final items = rentalItems(rental);

    if (items.isEmpty) {
      showMessage(
        'Penyewaan belum memiliki detail barang.',
        error: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Serahkan Barang'),
        content: Text(
          'Pastikan barang untuk ${customerName(rental)} '
          'sudah disiapkan dan siap diserahkan.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Serahkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.updatePenyewaan(
        id: rentalId(rental),
        status: 'sedang_disewa',
      );

      await loadRentals();
      widget.onChanged();

      showMessage('Barang berhasil diserahkan.');
    } catch (e) {
      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    }
  }

  // ==========================================
  // MENGHITUNG PEMBAYARAN PENYEWAAN
  // ==========================================

  Future<int> getTotalPembayaranSewa(String idSewa) async {
    final payments = await ApiService.getPembayaranAdmin();

    int totalPaid = 0;

    for (final payment in payments) {
      final paymentRentalId = payment['id_sewa']?.toString();
      final paymentType =
          payment['jenis_pembayaran']?.toString();
      final paymentStatus =
          payment['status_pembayaran']?.toString();

      if (paymentRentalId == idSewa &&
          paymentType == 'sewa' &&
          paymentStatus == 'berhasil') {
        totalPaid += numberValue(payment['jumlah_bayar']);
      }
    }

    return totalPaid;
  }

  // ==========================================
  // CATAT PEMBAYARAN
  // ==========================================

  Future<void> recordPayment(
    Map<String, dynamic> rental,
  ) async {
    if (isProcessingPayment) return;

    final id = rentalId(rental);
    final total = rentalTotal(rental);

    if (id == '-' || id.isEmpty) {
      showMessage(
        'ID penyewaan tidak ditemukan.',
        error: true,
      );
      return;
    }

    if (total <= 0) {
      showMessage(
        'Total penyewaan tidak valid.',
        error: true,
      );
      return;
    }

    if (rentalStatus(rental) == 'dibatalkan') {
      showMessage(
        'Penyewaan yang dibatalkan tidak dapat dibayar.',
        error: true,
      );
      return;
    }

    setState(() {
      isProcessingPayment = true;
    });

    try {
      final paid = await getTotalPembayaranSewa(id);
      final remaining = total - paid;

      if (!mounted) return;

      if (remaining <= 0) {
        showMessage('Penyewaan ini sudah lunas.');
        return;
      }

      String selectedMethod = 'qris';

      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                title: const Text('Catat Pembayaran'),
                content: SizedBox(
                  width: 380,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pelanggan: ${customerName(rental)}',
                      ),
                      const SizedBox(height: 14),
                      detailRow(
                        'Total penyewaan',
                        rupiah(total),
                      ),
                      detailRow(
                        'Sudah dibayar',
                        rupiah(paid),
                      ),
                      const Divider(),
                      detailRow(
                        'Sisa pembayaran',
                        rupiah(remaining),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedMethod,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Metode pembayaran',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'qris',
                            child: Text('QRIS'),
                          ),
                          DropdownMenuItem(
                            value: 'tunai',
                            child: Text('Tunai'),
                          ),
                          DropdownMenuItem(
                            value: 'transfer',
                            child: Text('Transfer'),
                          ),
                          DropdownMenuItem(
                            value: 'e_wallet',
                            child: Text('E-Wallet'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;

                          setDialogState(() {
                            selectedMethod = value;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Colors.orange,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Pastikan uang sudah diterima oleh toko '
                                'sebelum mengonfirmasi pembayaran.',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext, false);
                    },
                    child: const Text('Batal'),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(dialogContext, true);
                    },
                    icon: const Icon(Icons.verified),
                    label: const Text('Konfirmasi Berhasil'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (confirmed != true) return;

      await ApiService.createPembayaran(
        idSewa: id,
        jumlahBayar: remaining,
        metodePembayaran: selectedMethod,
        jenisPembayaran: 'sewa',
        statusPembayaran: 'berhasil',
        keterangan: 'Pembayaran penyewaan #$id',
      );

      if (!mounted) return;

      await loadRentals();
      widget.onChanged();

      showMessage(
        'Pembayaran ${rupiah(remaining)} berhasil dicatat.',
      );
    } catch (e) {
      if (!mounted) return;

      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          isProcessingPayment = false;
        });
      }
    }
  }

  // ==========================================
  // PROSES PENGEMBALIAN
  // ==========================================

  Future<void> processReturn(
    Map<String, dynamic> rental,
  ) async {
    final items = rentalItems(rental);

    if (items.isEmpty) {
      showMessage(
        'Detail barang penyewaan tidak ditemukan.',
        error: true,
      );
      return;
    }

    final conditions = <String, String>{};

    for (final item in items) {
      final id = valueText(item['id_detail_sewa'], '');

      if (id.isNotEmpty) {
        conditions[id] = valueText(
          item['kondisi_masuk'],
          'baik',
        );
      }
    }

    final noteController = TextEditingController(
      text: valueText(rental['catatan'], ''),
    );

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Proses Pengembalian'),
              content: SizedBox(
                width: 480,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Pelanggan: ${customerName(rental)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Periksa kondisi setiap barang yang dikembalikan.',
                      ),
                      const SizedBox(height: 12),
                      ...items.map((item) {
                        final id = valueText(
                          item['id_detail_sewa'],
                          '',
                        );

                        final barangName = itemName(item);

                        final unit = asMap(
                          item['detail_barang'] ??
                              item['detailBarang'],
                        );

                        final kodeUnit = valueText(
                          unit['kode_unit'],
                          '',
                        );

                        final hasDetailId = id.isNotEmpty;

                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  barangName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (kodeUnit.isNotEmpty)
                                  Text('Kode unit: $kodeUnit'),
                                Text(
                                  'Jumlah: ${valueText(item['jumlah'], '1')}',
                                ),
                                const SizedBox(height: 8),
                                if (hasDetailId)
                                  DropdownButtonFormField<String>(
                                    initialValue: conditions[id],
                                    isExpanded: true,
                                    decoration:
                                        const InputDecoration(
                                      labelText: 'Kondisi saat kembali',
                                      border: OutlineInputBorder(),
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'baik',
                                        child: Text('Baik'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'rusak_ringan',
                                        child: Text('Rusak Ringan'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'rusak_berat',
                                        child: Text('Rusak Berat'),
                                      ),
                                      DropdownMenuItem(
                                        value: 'hilang',
                                        child: Text('Hilang'),
                                      ),
                                    ],
                                    onChanged: (value) {
                                      if (value == null) return;

                                      setDialogState(() {
                                        conditions[id] = value;
                                      });
                                    },
                                  )
                                else
                                  const Text(
                                    'ID detail barang tidak tersedia.',
                                    style: TextStyle(
                                      color: Colors.orange,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 10),
                      TextField(
                        controller: noteController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Catatan pengembalian',
                          hintText:
                              'Contoh: Barang diterima dalam kondisi baik.',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Batal'),
                ),
                FilledButton.icon(
                  onPressed: conditions.length == items.length
                      ? () {
                          Navigator.pop(dialogContext, true);
                        }
                      : null,
                  icon: const Icon(Icons.assignment_return),
                  label: const Text('Selesaikan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true) {
      noteController.dispose();
      return;
    }

    try {
      for (final entry in conditions.entries) {
        await ApiService.updateDetailPenyewaan(
          id: entry.key,
          kondisiMasuk: entry.value,
        );
      }

      final now = DateTime.now();

      final tanggalPengembalian =
          '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';

      await ApiService.returnPenyewaan(
        id: rentalId(rental),
        tanggalPengembalian: tanggalPengembalian,
        catatan: noteController.text,
      );

      await loadRentals();
      widget.onChanged();

      showMessage('Pengembalian berhasil diselesaikan.');
    } catch (e) {
      showMessage(
        e.toString().replaceFirst('Exception: ', ''),
        error: true,
      );
    } finally {
      noteController.dispose();
    }
  }

  // ==========================================
  // BARIS INFORMASI DETAIL
  // ==========================================

  Widget detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DETAIL PENYEWAAN
  // ==========================================

  void showRentalDetail(Map<String, dynamic> rental) {
    final items = rentalItems(rental);
    final status = rentalStatus(rental);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Detail Penyewaan #${rentalId(rental)}'),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Penyewa: ${customerName(rental)}'),
                Text('Nomor HP: ${customerPhone(rental)}'),
                const SizedBox(height: 5),
                detailRow(
                  'Tanggal mulai',
                  rentalStartDate(rental),
                ),
                detailRow(
                  'Rencana kembali',
                  rentalEndDate(rental),
                ),
                detailRow(
                  'Status',
                  statusLabel(status),
                ),
                const Divider(height: 24),
                const Text(
                  'Barang yang Disewa',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (items.isEmpty)
                  const Text('Belum ada detail barang.')
                else
                  ...items.map((item) {
                    final unit = asMap(
                      item['detail_barang'] ??
                          item['detailBarang'],
                    );

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            itemName(item),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          detailRow(
                            'Jumlah',
                            valueText(item['jumlah'], '1'),
                          ),
                          detailRow(
                            'Harga per hari',
                            rupiah(
                              numberValue(item['harga_per_hari']),
                            ),
                          ),
                          detailRow(
                            'Durasi',
                            '${valueText(item['durasi_hari'], '0')} hari',
                          ),
                          detailRow(
                            'Subtotal',
                            rupiah(itemSubtotal(item)),
                          ),
                          if (unit['kode_unit'] != null)
                            detailRow(
                              'Kode unit',
                              valueText(unit['kode_unit']),
                            ),
                          if (item['kondisi_masuk'] != null)
                            detailRow(
                              'Kondisi kembali',
                              valueText(item['kondisi_masuk']),
                            ),
                        ],
                      ),
                    );
                  }),
                const Divider(),
                detailRow(
                  'Total penyewaan',
                  rupiah(rentalTotal(rental)),
                ),
                if (rental['catatan'] != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Catatan: ${rental['catatan']}',
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          if (status == 'menunggu')
            FilledButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await confirmRental(rental);
              },
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Konfirmasi'),
            ),

          if (status == 'dikonfirmasi')
            FilledButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await handoverRental(rental);
              },
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Serahkan Barang'),
            ),

          if (status == 'sedang_disewa')
            FilledButton.icon(
              onPressed: () async {
                Navigator.pop(dialogContext);
                await processReturn(rental);
              },
              icon: const Icon(Icons.assignment_return),
              label: const Text('Proses Pengembalian'),
            ),

          if (status != 'dibatalkan')
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
              onPressed: isProcessingPayment
                  ? null
                  : () async {
                      Navigator.pop(dialogContext);
                      await recordPayment(rental);
                    },
              icon: const Icon(Icons.payments),
              label: const Text('Catat Pembayaran'),
            ),

          if (status == 'menunggu' || status == 'dikonfirmasi')
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              onPressed: () async {
                Navigator.pop(dialogContext);
                await cancelRental(rental);
              },
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('Batalkan Penyewaan'),
            ),

          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // KARTU PENYEWAAN
  // ==========================================

  Widget rentalCard(Map<String, dynamic> rental) {
    final status = rentalStatus(rental);
    final items = rentalItems(rental);
    final color = statusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => showRentalDetail(rental),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 7,
        ),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(
            Icons.camera_alt,
            color: color,
          ),
        ),
        title: Text(
          customerName(rental),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 5),
          child: Text(
            'Penyewaan #${rentalId(rental)}\n'
            '${items.length} jenis barang • '
            '${rentalStartDate(rental)}',
          ),
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                rupiah(rentalTotal(rental)),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                statusLabel(status),
                style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final selectedStatus = filterStatus(filter);

    final visible = rentals.where((rental) {
      return selectedStatus.isEmpty ||
          rentalStatus(rental) == selectedStatus;
    }).toList();

    final compact = MediaQuery.sizeOf(context).width < 430;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${rentals.length} transaksi tercatat',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: isLoading ? null : loadRentals,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: compact ? 42 : 45,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: 7),
              itemBuilder: (context, index) {
                final item = filters[index];

                return ChoiceChip(
                  label: Text(item),
                  selected: filter == item,
                  onSelected: (_) {
                    setState(() {
                      filter = item;
                    });
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_off,
                                size: 45,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                errorMessage!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: loadRentals,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : visible.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada data penyewaan',
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: loadRentals,
                            child: ListView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              itemCount: visible.length,
                              itemBuilder: (context, index) {
                                return rentalCard(visible[index]);
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
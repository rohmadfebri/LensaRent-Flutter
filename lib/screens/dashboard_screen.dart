// screens/dashboard_screen.dart
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../services/api_service.dart';
import '../utils/format.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const DashboardScreen({
    super.key,
    required this.onNavigate,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Map<String, dynamic>>> _rentalsFuture;
  late Future<int> _paymentTotalFuture;

  @override
  void initState() {
    super.initState();
    _loadRentals();
    _loadPayments();
  }

  void _loadRentals() {
    _rentalsFuture = ApiService.getPenyewaan();
  }

  void _loadPayments() {
    _paymentTotalFuture = ApiService.getTotalPembayaranAdmin();
  }

  Future<void> _refreshRentals() async {
    setState(() {
      _loadRentals();
      _loadPayments();
    });

    await Future.wait([
      _rentalsFuture,
      _paymentTotalFuture,
    ]);
  }

  String _customerName(Map<String, dynamic> rental) {
    final pelanggan = rental['pelanggan'];

    if (pelanggan is Map) {
      return (pelanggan['nama_pelanggan'] ??
              pelanggan['nama'] ??
              'Pelanggan')
          .toString();
    }

    return 'Pelanggan';
  }

  String _rentalDate(Map<String, dynamic> rental) {
    final date = rental['tanggal_pesan'] ??
        rental['tanggal_sewa'] ??
        rental['created_at'];

    if (date == null) return '-';

    final value = date.toString();

    if (value.length >= 10) {
      return value.substring(0, 10);
    }

    return value;
  }

  String _rentalStatus(Map<String, dynamic> rental) {
    final status = rental['status_sewa']?.toString() ?? '';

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

  Color _statusColor(Map<String, dynamic> rental) {
    final status = rental['status_sewa']?.toString() ?? '';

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

  int _rentalTotal(Map<String, dynamic> rental) {
    final total = rental['total_biaya'];

    if (total == null) return 0;

    if (total is num) {
      return total.round();
    }

    return double.tryParse(total.toString())?.round() ?? 0;
  }

  // ==========================================
  // MENGHITUNG PENYEWAAN DARI DATABASE
  // ==========================================

  int _countRentalByStatus(
    List<Map<String, dynamic>> rentals,
    String status,
  ) {
    return rentals.where((rental) {
      return rental['status_sewa']?.toString().trim().toLowerCase() ==
          status;
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    final available =
        AppData.cameras.where((c) => c.isAvailable).length;

    final width = MediaQuery.sizeOf(context).width;

    return RefreshIndicator(
      onRefresh: _refreshRentals,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        children: [
          const SizedBox(height: 5),

          // ==========================================
          // HEADER
          // ==========================================

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF4169F5),
              borderRadius: BorderRadius.circular(19),
            ),
            child: Text(
              'Halo, ${AppData.userName}! 👋\n'
              'Selamat datang di LensaRent.',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold,
                height: 1.5,
              ),
            ),
          ),

          const SizedBox(height: 20),

          // ==========================================
          // RINGKASAN
          // ==========================================

          const Text(
            'Ringkasan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 11),

          GridView.count(
            crossAxisCount: width > 650 ? 4 : 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: width > 650 ? 1.8 : 1.55,
            children: [
              SummaryCard(
                title: 'Total Kamera',
                value: '${AppData.cameras.length}',
                icon: Icons.camera_alt,
                color: Colors.blue,
              ),

              SummaryCard(
                title: 'Tersedia',
                value: '$available',
                icon: Icons.check_circle_outline,
                color: Colors.green,
              ),

              // ======================================
              // SEDANG DISEWA DARI DATABASE
              // ======================================

              FutureBuilder<List<Map<String, dynamic>>>(
                future: _rentalsFuture,
                builder: (context, snapshot) {
                  String value;

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    value = 'Memuat...';
                  } else if (snapshot.hasError) {
                    value = 'Gagal';
                  } else {
                    final rentals = snapshot.data ?? [];

                    final active = _countRentalByStatus(
                      rentals,
                      'sedang_disewa',
                    );

                    value = '$active';
                  }

                  return SummaryCard(
                    title: 'Sedang Disewa',
                    value: value,
                    icon: Icons.inventory_2_outlined,
                    color: Colors.orange,
                  );
                },
              ),

              // ======================================
              // PEMBAYARAN DARI DATABASE
              // ======================================

              FutureBuilder<int>(
                future: _paymentTotalFuture,
                builder: (context, snapshot) {
                  String value;

                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    value = 'Memuat...';
                  } else if (snapshot.hasError) {
                    value = 'Gagal';
                  } else {
                    value = rupiah(snapshot.data ?? 0);
                  }

                  return SummaryCard(
                    title: 'Pembayaran',
                    value: value,
                    icon: Icons.payments_outlined,
                    color: Colors.purple,
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ==========================================
          // AKSES CEPAT
          // ==========================================

          const Text(
            'Akses Cepat',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 11),

          Row(
            children: [
              Expanded(
                child: _quickButton(
                  'Data Kamera',
                  Icons.camera_alt_outlined,
                  () => widget.onNavigate(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickButton(
                  'Buat Penyewaan',
                  Icons.add_circle_outline,
                  () => widget.onNavigate(2),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ==========================================
          // PENYEWAAN TERBARU DARI API
          // ==========================================

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Penyewaan Terbaru',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: _refreshRentals,
                icon: const Icon(Icons.refresh),
                tooltip: 'Muat ulang',
              ),
            ],
          ),

          const SizedBox(height: 5),

          FutureBuilder<List<Map<String, dynamic>>>(
            future: _rentalsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(25),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                );
              }

              if (snapshot.hasError) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 35,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Gagal memuat penyewaan.',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          snapshot.error.toString(),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: _refreshRentals,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final rentals = snapshot.data ?? [];

              if (rentals.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'Belum ada transaksi penyewaan.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  ),
                );
              }

              final latestRentals = rentals.take(5).toList();

              return Column(
                children: latestRentals.map((rental) {
                  final statusColor = _statusColor(rental);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFEAF0FF),
                        child: Icon(
                          Icons.camera_alt,
                          color: Color(0xFF4169F5),
                        ),
                      ),
                      title: Text(
                        _customerName(rental),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 5),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ID: ${rental['id_sewa'] ?? '-'}',
                            ),
                            Text(_rentalDate(rental)),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(
                                  alpha: 0.12,
                                ),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                _rentalStatus(rental),
                                style: TextStyle(
                                  color: statusColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: Text(
                        rupiah(_rentalTotal(rental)),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // ==========================================
  // TOMBOL AKSES CEPAT
  // ==========================================

  Widget _quickButton(
    String title,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: const Color(0xFF4169F5),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
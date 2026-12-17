// screens/customer_home_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_service.dart';

import 'customer_cameras_screen.dart';
import 'customer_rentals_screen.dart';
import 'customer_profile_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() =>
      _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int selectedIndex = 0;
  String userName = 'Pelanggan';

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      userName = prefs.getString('profile_name') ?? 'Pelanggan';
    });
  }

  void changePage(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _CustomerDashboard(
        userName: userName,
        onBrowse: () => changePage(1),
        onRentals: () => changePage(2),
      ),

      const CustomerCamerasScreen(),

      CustomerRentalsScreen(
        onChanged: () {
          setState(() {});
        },
      ),

      CustomerProfileScreen(
        onChanged: () {
          setState(() {});
        },
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: changePage,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.camera_alt_outlined),
            selectedIcon: Icon(Icons.camera_alt),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Penyewaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DASHBOARD PELANGGAN
// =====================================================

class _CustomerDashboard extends StatefulWidget {
  final String userName;
  final VoidCallback onBrowse;
  final VoidCallback onRentals;

  const _CustomerDashboard({
    required this.userName,
    required this.onBrowse,
    required this.onRentals,
  });

  @override
  State<_CustomerDashboard> createState() =>
      _CustomerDashboardState();
}

class _CustomerDashboardState extends State<_CustomerDashboard> {
  late Future<Map<String, dynamic>> pembayaranFuture;

  @override
  void initState() {
    super.initState();
    loadPembayaran();
  }

  void loadPembayaran() {
    pembayaranFuture = ApiService.getPembayaranPelanggan();
  }

  Future<void> refreshPembayaran() async {
    setState(() {
      loadPembayaran();
    });

    try {
      await pembayaranFuture;
    } catch (_) {
      // Error ditampilkan melalui FutureBuilder.
    }
  }

  // =====================================================
  // FORMAT RUPIAH
  // =====================================================

  String formatRupiah(dynamic value) {
    final nominal = value is num
        ? value.round()
        : (double.tryParse(value.toString()) ?? 0).round();

    final angka = nominal.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < angka.length; i++) {
      buffer.write(angka[i]);

      final posisi = angka.length - i - 1;

      if (posisi > 0 && posisi % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'LensaRent',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: refreshPembayaran,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),

                Text(
                  'Halo, ${widget.userName}!',
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Selamat datang kembali di LensaRent.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),

                const SizedBox(height: 24),

                // ==========================================
                // RINGKASAN PEMBAYARAN
                // ==========================================

                _paymentCard(context),

                const SizedBox(height: 28),

                // ==========================================
                // BANNER KATALOG
                // ==========================================

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.camera_alt,
                        size: 44,
                        color: primaryColor,
                      ),

                      const SizedBox(height: 18),

                      const Text(
                        'Temukan Kamera Favoritmu',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        'Sewa berbagai kamera untuk kebutuhan '
                        'fotografi dan videografi kamu.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: widget.onBrowse,
                          icon: const Icon(
                            Icons.camera_alt_outlined,
                          ),
                          label: const Text(
                            'Lihat Katalog Kamera',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'Layanan Kami',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _serviceCard(
                        context,
                        icon: Icons.camera_alt_outlined,
                        title: 'Katalog Kamera',
                        subtitle: 'Pilih kamera',
                        onTap: widget.onBrowse,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: _serviceCard(
                        context,
                        icon: Icons.receipt_long_outlined,
                        title: 'Penyewaan',
                        subtitle: 'Lihat pesanan',
                        onTap: widget.onRentals,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.grey.shade300,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: primaryColor,
                        size: 28,
                      ),

                      const SizedBox(width: 14),

                      const Expanded(
                        child: Text(
                          'Pilih kamera yang kamu inginkan dan '
                          'nikmati kemudahan penyewaan di LensaRent.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // KARTU TOTAL PEMBAYARAN
  // =====================================================

  Widget _paymentCard(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: FutureBuilder<Map<String, dynamic>>(
        future: pembayaranFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 32,
                ),
                SizedBox(height: 16),
                Text(
                  'Total Pembayaran Berhasil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 12),
                SizedBox(
                  height: 28,
                  width: 28,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Memuat data pembayaran...',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ],
            );
          }

          if (snapshot.hasError) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: Colors.white,
                  size: 32,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Total Pembayaran Berhasil',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Gagal memuat pembayaran',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  snapshot.error.toString(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: refreshPembayaran,
                  icon: const Icon(
                    Icons.refresh,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Coba Lagi',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          }

          final data = snapshot.data ?? {};

          final total = data['total_pembayaran'] ?? 0;
          final jumlahTransaksi = data['jumlah_transaksi'] ?? 0;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Colors.white,
                size: 32,
              ),

              const SizedBox(height: 16),

              const Text(
                'Total Pembayaran Berhasil',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                formatRupiah(total),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Colors.white70,
                    size: 17,
                  ),

                  const SizedBox(width: 7),

                  Text(
                    '$jumlahTransaksi transaksi pembayaran',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),

                  const Spacer(),

                  IconButton(
                    onPressed: refreshPembayaran,
                    tooltip: 'Muat ulang',
                    icon: const Icon(
                      Icons.refresh,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // =====================================================
  // KARTU LAYANAN
  // =====================================================

  Widget _serviceCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 32,
                color: Theme.of(context).colorScheme.primary,
              ),

              const SizedBox(height: 16),

              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 5),

              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
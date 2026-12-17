// screens/customer_cameras_screen.dart
import 'package:flutter/material.dart';

import '../models/camera.dart';
import '../services/api_service.dart';

class CustomerCamerasScreen extends StatefulWidget {
  const CustomerCamerasScreen({super.key});

  @override
  State<CustomerCamerasScreen> createState() =>
      _CustomerCamerasScreenState();
}

class _CustomerCamerasScreenState
    extends State<CustomerCamerasScreen> {
  List<Camera> cameras = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadCameras();
  }

  // ==========================================
  // FORMAT RUPIAH
  // ==========================================

  String formatRupiah(int price) {
    return 'Rp${price.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  // ==========================================
  // AMBIL DATA DARI API
  // ==========================================

  Future<void> loadCameras() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await ApiService.getCameras();

      if (!mounted) return;

      setState(() {
        cameras = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
        isLoading = false;
      });
    }
  }

  // ==========================================
  // DETAIL KAMERA
  // ==========================================

  void showCameraDetail(BuildContext context, Camera camera) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 45,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (camera.imagePath != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        camera.imagePath!,
                        width: double.infinity,
                        height: 190,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 190,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(
                                Icons.camera_alt,
                                size: 60,
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  else
                    Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        size: 60,
                      ),
                    ),

                  const SizedBox(height: 20),

                  Text(
                    camera.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text('ID Barang: ${camera.id}'),
                  Text('Kategori: ${camera.category}'),

                  const SizedBox(height: 12),

                  Text(
                    '${formatRupiah(camera.pricePerDay)} / hari',
                    style: const TextStyle(
                      fontSize: 18,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Deskripsi',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(
                    camera.description.isEmpty
                        ? 'Tidak ada deskripsi.'
                        : camera.description,
                  ),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        camera.isAvailable
                            ? 'Tersedia untuk disewa'
                            : 'Stok tidak tersedia',
                        style: TextStyle(
                          color: camera.isAvailable
                              ? Colors.green
                              : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Tutup'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // ITEM KATALOG
  // ==========================================

  Widget cameraCard(Camera camera) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),

        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: camera.imagePath != null
              ? Image.network(
                  camera.imagePath!,
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey.shade200,
                      child: const Icon(Icons.camera_alt),
                    );
                  },
                )
              : Container(
                  width: 60,
                  height: 60,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.camera_alt),
                ),
        ),

        title: Text(
          camera.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(camera.category),

            const SizedBox(height: 5),

            Text(
              '${formatRupiah(camera.pricePerDay)} / hari',
              style: const TextStyle(
                color: Colors.green,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              camera.isAvailable ? 'Tersedia' : 'Tidak tersedia',
              style: TextStyle(
                color: camera.isAvailable
                    ? Colors.green
                    : Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        trailing: const Icon(Icons.arrow_forward_ios),

        onTap: () => showCameraDetail(context, camera),
      ),
    );
  }

  // ==========================================
  // TAMPILAN UTAMA
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog Kamera'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            onPressed: loadCameras,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )

          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          size: 55,
                          color: Colors.red,
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Gagal Memuat Katalog',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 20),

                        ElevatedButton.icon(
                          onPressed: loadCameras,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                )

              : cameras.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada kamera tersedia.',
                      ),
                    )

                  : RefreshIndicator(
                      onRefresh: loadCameras,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        itemCount: cameras.length,
                        itemBuilder: (context, index) {
                          return cameraCard(cameras[index]);
                        },
                      ),
                    ),
    );
  }
}
// screens/cameras_screen.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../models/camera.dart';
import '../services/api_service.dart';
import '../utils/format.dart';

class CamerasScreen extends StatefulWidget {
  final VoidCallback onChanged;

  const CamerasScreen({
    super.key,
    required this.onChanged,
  });

  @override
  State<CamerasScreen> createState() => _CamerasScreenState();
}

class _CamerasScreenState extends State<CamerasScreen> {
  List<Camera> cameras = [];
  List<Map<String, dynamic>> categories = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // ==========================================
  // MEMUAT DATA BARANG
  // ==========================================

  Future<void> loadData() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getBarang(),
        ApiService.getCategories(),
      ]);

      if (!mounted) return;

      setState(() {
        cameras = results[0] as List<Camera>;
        categories =
            results[1] as List<Map<String, dynamic>>;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  // ==========================================
  // TAMBAH DAN EDIT BARANG
  // ==========================================

  Future<void> showBarangForm({
    Camera? camera,
  }) async {
    if (categories.isEmpty) {
      try {
        final data = await ApiService.getCategories();

        if (!mounted) return;

        categories = data;
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mengambil kategori: $e'),
          ),
        );

        return;
      }
    }

    if (!mounted) return;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Kategori belum tersedia. Tambahkan kategori terlebih dahulu.',
          ),
        ),
      );

      return;
    }

    final name = TextEditingController(
      text: camera?.name ?? '',
    );

    final price = TextEditingController(
      text: camera?.pricePerDay.toString() ?? '',
    );

    final stock = TextEditingController(
      text: camera?.stok.toString() ?? '1',
    );

    final description = TextEditingController(
      text: camera?.description ?? '',
    );

    String? imagePath;

    String selectedType =
        camera?.jenisBarang ?? 'kamera';

    const validTypes = [
      'kamera',
      'lensa',
      'aksesoris',
    ];

    if (!validTypes.contains(selectedType)) {
      selectedType = 'kamera';
    }

    String? selectedCategory = camera?.idKategori;

    if (selectedCategory == null ||
        !categories.any(
          (item) =>
              item['id_kategori'].toString() ==
              selectedCategory,
        )) {
      selectedCategory =
          categories.first['id_kategori'].toString();
    }

    bool isSaving = false;

    final formKey = GlobalKey<FormState>();

    final dialogResult = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // ==================================
            // PILIH FOTO
            // ==================================

            Future<void> pickImage() async {
              try {
                final result = await FilePicker.pickFile(
                  type: FileType.image,
                );

                if (!context.mounted) return;

                if (result != null && result.path != null) {
                  setDialogState(() {
                    imagePath = result.path;
                  });
                }
              } catch (e) {
                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal memilih foto: $e'),
                  ),
                );
              }
            }

            // ==================================
            // SIMPAN BARANG
            // ==================================

            Future<void> save() async {
              if (!formKey.currentState!.validate()) {
                return;
              }

              setDialogState(() {
                isSaving = true;
              });

              try {
                if (camera == null) {
                  await ApiService.createBarang(
                    idKategori: selectedCategory!,
                    namaBarang: name.text.trim(),
                    jenisBarang: selectedType,
                    hargaSewa: price.text.trim(),
                    stok: stock.text.trim(),
                    deskripsi: description.text.trim(),
                    fotoPath: imagePath,
                  );
                } else {
                  await ApiService.updateBarang(
                    id: camera.id,
                    idKategori: selectedCategory!,
                    namaBarang: name.text.trim(),
                    jenisBarang: selectedType,
                    hargaSewa: price.text.trim(),
                    stok: stock.text.trim(),
                    deskripsi: description.text.trim(),
                    fotoPath: imagePath,
                  );
                }

                if (!dialogContext.mounted) return;

                Navigator.pop(dialogContext, true);
              } catch (e) {
                if (!context.mounted) return;

                setDialogState(() {
                  isSaving = false;
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Gagal menyimpan barang: $e',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            }

            return AlertDialog(
              title: Text(
                camera == null
                    ? 'Tambah Barang'
                    : 'Edit Barang',
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // FOTO BARANG

                        InkWell(
                          onTap: isSaving ? null : pickImage,
                          borderRadius:
                              BorderRadius.circular(15),
                          child: Container(
                            width: 150,
                            height: 125,
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF0FF),
                              borderRadius:
                                  BorderRadius.circular(15),
                            ),
                            child: imagePath != null
                                ? ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(15),
                                    child: Image.file(
                                      File(imagePath!),
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : camera?.imagePath != null &&
                                        camera!.imagePath!
                                            .startsWith('http')
                                    ? ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(15),
                                        child: Image.network(
                                          camera.imagePath!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (
                                            context,
                                            error,
                                            stackTrace,
                                          ) {
                                            return const Icon(
                                              Icons.camera_alt,
                                              size: 45,
                                            );
                                          },
                                        ),
                                      )
                                    : const Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.add_a_photo,
                                            color: Color(0xFF4169F5),
                                            size: 35,
                                          ),
                                          SizedBox(height: 8),
                                          Text('Pilih Foto'),
                                        ],
                                      ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // NAMA BARANG

                        TextFormField(
                          controller: name,
                          decoration: const InputDecoration(
                            labelText: 'Nama barang',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Nama barang wajib diisi';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // KATEGORI

                        DropdownButtonFormField<String>(
                          initialValue: selectedCategory,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Kategori',
                            border: OutlineInputBorder(),
                          ),
                          items: categories.map((item) {
                            return DropdownMenuItem<String>(
                              value:
                                  item['id_kategori'].toString(),
                              child: Text(
                                item['nama_kategori'].toString(),
                              ),
                            );
                          }).toList(),
                          onChanged: isSaving
                              ? null
                              : (value) {
                                  setDialogState(() {
                                    selectedCategory = value;
                                  });
                                },
                        ),

                        const SizedBox(height: 12),

                        // JENIS BARANG

                        DropdownButtonFormField<String>(
                          initialValue: selectedType,
                          decoration: const InputDecoration(
                            labelText: 'Jenis barang',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'kamera',
                              child: Text('Kamera'),
                            ),
                            DropdownMenuItem(
                              value: 'lensa',
                              child: Text('Lensa'),
                            ),
                            DropdownMenuItem(
                              value: 'aksesoris',
                              child: Text('Aksesoris'),
                            ),
                          ],
                          onChanged: isSaving
                              ? null
                              : (value) {
                                  if (value != null) {
                                    setDialogState(() {
                                      selectedType = value;
                                    });
                                  }
                                },
                        ),

                        const SizedBox(height: 12),

                        // HARGA SEWA

                        TextFormField(
                          controller: price,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga sewa per hari',
                            prefixText: 'Rp ',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final number =
                                int.tryParse(value ?? '');

                            if (number == null || number <= 0) {
                              return 'Masukkan harga yang valid';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // STOK

                        TextFormField(
                          controller: stock,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Stok barang',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final number =
                                int.tryParse(value ?? '');

                            if (number == null || number < 0) {
                              return 'Masukkan stok yang valid';
                            }

                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        // DESKRIPSI

                        TextFormField(
                          controller: description,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Deskripsi',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () {
                          Navigator.pop(dialogContext, false);
                        },
                  child: const Text('Batal'),
                ),

                FilledButton(
                  onPressed: isSaving ? null : save,
                  child: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    name.dispose();
    price.dispose();
    stock.dispose();
    description.dispose();

    if (dialogResult == true && mounted) {
      await loadData();

      if (!mounted) return;

      widget.onChanged();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            camera == null
                ? 'Barang berhasil ditambahkan.'
                : 'Barang berhasil diperbarui.',
          ),
        ),
      );
    }
  }

  // ==========================================
  // HAPUS BARANG
  // ==========================================

  Future<void> deleteCamera(Camera camera) async {
    if (!camera.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Barang sedang disewa dan tidak bisa dihapus.',
          ),
        ),
      );

      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Barang'),
          content: Text(
            'Yakin ingin menghapus ${camera.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true || !mounted) return;

    try {
      await ApiService.deleteBarang(camera.id);

      if (!mounted) return;

      await loadData();

      if (!mounted) return;

      widget.onChanged();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Barang berhasil dihapus.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus barang: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ==========================================
  // FOTO BARANG
  // ==========================================

  Widget buildImage(Camera camera) {
    final path = camera.imagePath;

    if (path == null || path.isEmpty) {
      return const Icon(
        Icons.camera_alt,
        size: 60,
        color: Color(0xFF4169F5),
      );
    }

    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            Icons.broken_image,
            size: 50,
            color: Colors.grey,
          );
        },
      );
    }

    final file = File(path);

    if (file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.contain,
      );
    }

    return const Icon(
      Icons.camera_alt,
      size: 60,
      color: Color(0xFF4169F5),
    );
  }

  // ==========================================
  // TAMPILAN HALAMAN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Column(
      children: [
        // HEADER

        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 12,
          ),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Daftar Peralatan',
                  style: TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ),

              IconButton(
                onPressed: isLoading ? null : loadData,
                icon: const Icon(Icons.refresh),
                tooltip: 'Muat ulang',
              ),

              const SizedBox(width: 5),

              FilledButton.icon(
                onPressed: () => showBarangForm(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),
        ),

        // KONTEN

        Expanded(
          child: isLoading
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
                              Icons.error_outline,
                              size: 50,
                              color: Colors.red,
                            ),

                            const SizedBox(height: 12),

                            Text(
                              errorMessage!,
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: 12),

                            FilledButton.icon(
                              onPressed: loadData,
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
                            'Belum ada data barang.',
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: loadData,
                          child: GridView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: width > 1000
                                  ? 4
                                  : width > 750
                                      ? 3
                                      : width > 500
                                          ? 3
                                          : 2,
                              crossAxisSpacing: 11,
                              mainAxisSpacing: 11,
                              childAspectRatio: 0.72,
                            ),
                            itemCount: cameras.length,
                            itemBuilder: (context, index) {
                              final camera = cameras[index];

                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius:
                                      BorderRadius.circular(17),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    // FOTO

                                    Expanded(
                                      child: Center(
                                        child: buildImage(camera),
                                      ),
                                    ),

                                    // NAMA

                                    Text(
                                      camera.name,
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    // KATEGORI

                                    Text(
                                      '${camera.category} • ${camera.jenisBarang ?? 'kamera'}',
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 11,
                                      ),
                                    ),

                                    const SizedBox(height: 5),

                                    // HARGA

                                    Text(
                                      '${rupiah(camera.pricePerDay)} / hari',
                                      maxLines: 1,
                                      style: const TextStyle(
                                        color: Color(0xFF4169F5),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),

                                    // STOK

                                    Text(
                                      'Stok: ${camera.stok}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                      ),
                                    ),

                                    // STATUS DAN AKSI

                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            camera.isAvailable
                                                ? 'Tersedia'
                                                : 'Tidak tersedia',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color:
                                                  camera.isAvailable
                                                      ? Colors.green
                                                      : Colors.orange,
                                            ),
                                          ),
                                        ),

                                        IconButton(
                                          visualDensity:
                                              VisualDensity.compact,
                                          tooltip: 'Edit',
                                          onPressed: () {
                                            showBarangForm(
                                              camera: camera,
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: Colors.blue,
                                          ),
                                        ),

                                        IconButton(
                                          visualDensity:
                                              VisualDensity.compact,
                                          tooltip: 'Hapus',
                                          onPressed: () {
                                            deleteCamera(camera);
                                          },
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ],
    );
  }
}
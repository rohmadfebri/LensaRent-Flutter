// models/camera.dart
class Camera {
  final String id;
  String name;
  String category;
  int pricePerDay;
  String? imagePath;
  String description;
  bool isAvailable;

  // Informasi tambahan dari database Laravel.
  String? jenisBarang;
  String? idKategori;
  int stok;

  Camera({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerDay,
    this.imagePath,
    this.description = '',
    this.isAvailable = true,
    this.jenisBarang,
    this.idKategori,
    this.stok = 0,
  });
}
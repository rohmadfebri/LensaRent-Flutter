// data/app_data.dart
import '../models/camera.dart';
import '../models/rental.dart';

class AppData {
  static String userName = 'Administrator';
  static const String email = 'admin@gmail.com';

  static String? profileImage;

  static final List<Camera> cameras = [
    Camera(
      id: 'CAM001',
      name: 'Sony A7 III',
      category: 'Mirrorless',
      pricePerDay: 250000,
      description: 'Full-frame mirrorless camera',
    ),
    Camera(
      id: 'CAM002',
      name: 'Canon EOS 90D',
      category: 'DSLR',
      pricePerDay: 175000,
      description: 'DSLR untuk foto dan video',
    ),
    Camera(
      id: 'CAM003',
      name: 'Fujifilm X-T4',
      category: 'Mirrorless',
      pricePerDay: 200000,
      description: 'Kamera mirrorless Fujifilm',
    ),
    Camera(
      id: 'CAM004',
      name: 'Sony A6400',
      category: 'Mirrorless',
      pricePerDay: 150000,
      description: 'Compact mirrorless camera',
    ),
    Camera(
      id: 'CAM005',
      name: 'Canon EOS R',
      category: 'Mirrorless',
      pricePerDay: 225000,
      description: 'Full-frame Canon mirrorless',
    ),
  ];

  static final List<Rental> rentals = [];
}
// models/rental.dart
class RentalItem {
  final String cameraName;
  final int pricePerDay;
  final int days;

  RentalItem({
    required this.cameraName,
    required this.pricePerDay,
    required this.days,
  });

  int get subtotal => pricePerDay * days;
}

class Rental {
  final String id;
  final String customerName;
  final String customerPhone;
  final DateTime startDate;
  final DateTime returnDate;
  final List<RentalItem> items;
  final int total;
  final int paid;
  final int deposit;

  String status;

  Rental({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.startDate,
    required this.returnDate,
    required this.items,
    required this.total,
    required this.paid,
    required this.deposit,
    this.status = 'Disewa',
  });

  int get totalDays {
    return returnDate.difference(startDate).inDays;
  }
}
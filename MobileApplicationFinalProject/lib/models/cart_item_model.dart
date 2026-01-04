// Cart Item Model (for local cart management)
class CartItem {
  final String medicineId;
  final String medicineName;
  final String pharmacyId;
  final String pharmacyName;
  final double price;
  final int quantity;
  final String? imageUrl;

  CartItem({
    required this.medicineId,
    required this.medicineName,
    required this.pharmacyId,
    required this.pharmacyName,
    required this.price,
    required this.quantity,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'medicineId': medicineId,
      'medicineName': medicineName,
      'pharmacyId': pharmacyId,
      'pharmacyName': pharmacyName,
      'price': price,
      'quantity': quantity,
      'imageUrl': imageUrl,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      medicineId: json['medicineId'] ?? '',
      medicineName: json['medicineName'] ?? '',
      pharmacyId: json['pharmacyId'] ?? '',
      pharmacyName: json['pharmacyName'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      quantity: json['quantity'] ?? 0,
      imageUrl: json['imageUrl'],
    );
  }

  CartItem copyWith({
    String? medicineId,
    String? medicineName,
    String? pharmacyId,
    String? pharmacyName,
    double? price,
    int? quantity,
    String? imageUrl,
  }) {
    return CartItem(
      medicineId: medicineId ?? this.medicineId,
      medicineName: medicineName ?? this.medicineName,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      pharmacyName: pharmacyName ?? this.pharmacyName,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  double get total => price * quantity;
}


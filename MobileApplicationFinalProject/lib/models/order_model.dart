// Import Pharmacy model
import 'pharmacy_model.dart';

// Helper function to safely convert to double (handles both String and num)
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

// Order Model
class Order {
  final String id;
  final String pharmacyId;
  final String customerId;
  final String status;
  final String? customerName;
  final String? customerEmail;
  final String? pharmacyName;
  final String? pharmacyLogo;
  final double totalPrice;
  final String deliveryAddressText;
  final double deliveryLat;
  final double deliveryLng;
  final String? notes;
  final DateTime createdAt;
  final List<OrderItem> items;
  final Pharmacy? pharmacy; // Populated on fetch

  Order({
    required this.id,
    required this.pharmacyId,
    required this.customerId,
    required this.status,
    this.customerName,
    this.customerEmail,
    this.pharmacyName,
    this.pharmacyLogo,
    required this.totalPrice,
    required this.deliveryAddressText,
    required this.deliveryLat,
    required this.deliveryLng,
    this.notes,
    required this.createdAt,
    this.items = const [],
    this.pharmacy,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? json['_id'] ?? '',
      pharmacyId: json['pharmacyId'] ?? json['pharmacy_id'] ?? '',
      customerId: json['customerId'] ?? json['customer_id'] ?? '',
      status: json['status'] ?? 'Pending',
      customerName: json['customerName'] ?? json['customer_name'],
      customerEmail: json['customerEmail'] ?? json['customer_email'],
      pharmacyName: json['pharmacyName'] ?? json['pharmacy_name'],
      pharmacyLogo: json['pharmacyLogo'] ?? json['pharmacy_logo'],
      totalPrice: _toDouble(json['totalPrice'] ?? json['total_price']),
      deliveryAddressText:
          json['deliveryAddressText'] ?? json['delivery_address_text'] ?? '',
      deliveryLat: _toDouble(json['deliveryLat'] ?? json['delivery_lat']),
      deliveryLng: _toDouble(json['deliveryLng'] ?? json['delivery_lng']),
      notes: json['notes'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
      items: json['items'] != null
          ? (json['items'] as List)
                .map((item) => OrderItem.fromJson(item))
                .toList()
          : [],
      pharmacy: json['pharmacy'] != null
          ? Pharmacy.fromJson(json['pharmacy'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pharmacyId': pharmacyId,
      'customerId': customerId,
      'status': status,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'pharmacyName': pharmacyName,
      'pharmacyLogo': pharmacyLogo,
      'totalPrice': totalPrice,
      'deliveryAddressText': deliveryAddressText,
      'deliveryLat': deliveryLat,
      'deliveryLng': deliveryLng,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

// OrderItem Model
class OrderItem {
  final String id;
  final String orderId;
  final String medicineId;
  final String nameSnapshot;
  final double priceSnapshot;
  final int qty;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.medicineId,
    required this.nameSnapshot,
    required this.priceSnapshot,
    required this.qty,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? json['_id'] ?? '',
      orderId: json['orderId'] ?? json['order_id'] ?? '',
      medicineId: json['medicineId'] ?? json['medicine_id'] ?? '',
      nameSnapshot: json['nameSnapshot'] ?? json['name_snapshot'] ?? '',
      priceSnapshot: _toDouble(json['priceSnapshot'] ?? json['price_snapshot']),
      qty: json['qty'] ?? json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'medicineId': medicineId,
      'nameSnapshot': nameSnapshot,
      'priceSnapshot': priceSnapshot,
      'qty': qty,
    };
  }
}

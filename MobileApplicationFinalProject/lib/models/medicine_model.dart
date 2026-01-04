// Medicine Model
class Medicine {
  final String id;
  final String pharmacyId;
  final String name;
  final String category;
  final String? description;
  final String? dosage;
  final double price;
  final int stockQty;
  final DateTime? expiryDate;
  final List<String> imageUrls;
  final DateTime? createdAt;

  Medicine({
    required this.id,
    required this.pharmacyId,
    required this.name,
    required this.category,
    this.description,
    this.dosage,
    required this.price,
    required this.stockQty,
    this.expiryDate,
    this.imageUrls = const [],
    this.createdAt,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      pharmacyId: json['pharmacyId']?.toString() ?? json['pharmacy_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      description: json['description']?.toString(),
      dosage: json['dosage']?.toString(),
      price: _parseDouble(json['price']),
      stockQty: _parseInt(json['stockQty'] ?? json['stock_qty']),
      expiryDate: _parseDateTime(json['expiryDate'] ?? json['expiry_date']),
      imageUrls: _parseImageUrls(json['imageUrls'] ?? json['image_urls']),
      createdAt: _parseDateTime(json['createdAt'] ?? json['created_at']),
    );
  }

  // Helper to safely parse double from various types
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  // Helper to safely parse int from various types
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  // Helper to safely parse DateTime
  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  // Helper to safely parse image URLs list
  static List<String> _parseImageUrls(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    if (value is String) {
      // Try to parse as JSON array string
      try {
        if (value.startsWith('[')) {
          // It's a JSON string array, but we've already parsed it in backend
          return [];
        }
        return [value];
      } catch (_) {
        return [value];
      }
    }
    return [];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pharmacyId': pharmacyId,
      'name': name,
      'category': category,
      'description': description,
      'dosage': dosage,
      'price': price,
      'stockQty': stockQty,
      'expiryDate': expiryDate?.toIso8601String(),
      'imageUrls': imageUrls,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  bool get isInStock => stockQty > 0;

  Medicine copyWith({
    String? id,
    String? pharmacyId,
    String? name,
    String? category,
    String? description,
    String? dosage,
    double? price,
    int? stockQty,
    DateTime? expiryDate,
    List<String>? imageUrls,
    DateTime? createdAt,
  }) {
    return Medicine(
      id: id ?? this.id,
      pharmacyId: pharmacyId ?? this.pharmacyId,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      dosage: dosage ?? this.dosage,
      price: price ?? this.price,
      stockQty: stockQty ?? this.stockQty,
      expiryDate: expiryDate ?? this.expiryDate,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

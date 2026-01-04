// Pharmacy Model
class Pharmacy {
  final String id;
  final String ownerId;
  final String name;
  final String? logoUrl;
  final String address;
  final double lat;
  final double lng;
  final String phone;
  final Map<String, String>? hours;
  final double ratingAvg;
  final bool isFeatured;
  final double? distance;

  Pharmacy({
    required this.id,
    required this.ownerId,
    required this.name,
    this.logoUrl,
    required this.address,
    required this.lat,
    required this.lng,
    required this.phone,
    this.hours,
    this.ratingAvg = 0.0,
    this.isFeatured = false,
    this.distance,
  });

  factory Pharmacy.fromJson(Map<String, dynamic> json) {
    return Pharmacy(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      ownerId: json['ownerId']?.toString() ?? json['owner_id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      logoUrl: json['logoUrl']?.toString() ?? json['logo_url']?.toString(),
      address: json['address']?.toString() ?? '',
      lat: _parseDouble(json['lat'] ?? json['latitude']),
      lng: _parseDouble(json['lng'] ?? json['longitude']),
      phone: json['phone']?.toString() ?? '',
      hours: _parseHours(json['hours']),
      ratingAvg: _parseDouble(json['ratingAvg'] ?? json['rating_avg']),
      isFeatured: _parseBool(json['isFeatured'] ?? json['is_featured']),
      distance: json['distance'] != null ? _parseDouble(json['distance']) : null,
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

  // Helper to safely parse bool from various types
  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    if (value is int) return value == 1;
    return false;
  }

  // Helper to safely parse hours map
  static Map<String, String>? _parseHours(dynamic value) {
    if (value == null) return null;
    if (value is Map) {
      try {
        return Map<String, String>.from(
          value.map((key, val) => MapEntry(key.toString(), val.toString())),
        );
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'logoUrl': logoUrl,
      'address': address,
      'lat': lat,
      'lng': lng,
      'phone': phone,
      'hours': hours,
      'ratingAvg': ratingAvg,
      'isFeatured': isFeatured,
    };
  }

  Pharmacy copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? logoUrl,
    String? address,
    double? lat,
    double? lng,
    String? phone,
    Map<String, String>? hours,
    double? ratingAvg,
    bool? isFeatured,
    double? distance,
  }) {
    return Pharmacy(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      address: address ?? this.address,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      phone: phone ?? this.phone,
      hours: hours ?? this.hours,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      isFeatured: isFeatured ?? this.isFeatured,
      distance: distance ?? this.distance,
    );
  }
}

// Import models
import 'pharmacy_model.dart';
import 'user_model.dart';

// Message Thread Model
class MessageThread {
  final String id;
  final String pharmacyId;
  final String customerId;
  final DateTime? lastMessageAt;
  final Pharmacy? pharmacy; // Populated on fetch
  final User? customer; // Populated on fetch
  // Flat fields from backend (when not nested)
  final String? customerName;
  final String? customerEmail;
  final String? pharmacyName;
  final String? pharmacyLogo;

  MessageThread({
    required this.id,
    required this.pharmacyId,
    required this.customerId,
    this.lastMessageAt,
    this.pharmacy,
    this.customer,
    this.customerName,
    this.customerEmail,
    this.pharmacyName,
    this.pharmacyLogo,
  });

  // Helper to get display name
  String get displayCustomerName =>
      customer?.name ?? customerName ?? 'Customer';
  String get displayPharmacyName =>
      pharmacy?.name ?? pharmacyName ?? 'Pharmacy';

  factory MessageThread.fromJson(Map<String, dynamic> json) {
    return MessageThread(
      id: json['id'] ?? json['_id'] ?? '',
      pharmacyId: json['pharmacyId'] ?? json['pharmacy_id'] ?? '',
      customerId: json['customerId'] ?? json['customer_id'] ?? '',
      lastMessageAt: json['lastMessageAt'] != null
          ? DateTime.parse(json['lastMessageAt'])
          : json['last_message_at'] != null
          ? DateTime.parse(json['last_message_at'])
          : null,
      pharmacy: json['pharmacy'] != null
          ? Pharmacy.fromJson(json['pharmacy'])
          : null,
      customer: json['customer'] != null
          ? User.fromJson(json['customer'])
          : null,
      // Parse flat fields from backend
      customerName: json['customer_name'] ?? json['customerName'],
      customerEmail: json['customer_email'] ?? json['customerEmail'],
      pharmacyName: json['pharmacy_name'] ?? json['pharmacyName'],
      pharmacyLogo: json['pharmacy_logo'] ?? json['pharmacyLogo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pharmacyId': pharmacyId,
      'customerId': customerId,
      'lastMessageAt': lastMessageAt?.toIso8601String(),
    };
  }
}

// Message Model
class Message {
  final String id;
  final String threadId;
  final String senderRole; // 'customer' or 'pharmacyOwner'
  final String text;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.threadId,
    required this.senderRole,
    required this.text,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? json['_id'] ?? '',
      threadId: json['threadId'] ?? json['thread_id'] ?? '',
      senderRole: json['senderRole'] ?? json['sender_role'] ?? 'customer',
      text: json['text'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'threadId': threadId,
      'senderRole': senderRole,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

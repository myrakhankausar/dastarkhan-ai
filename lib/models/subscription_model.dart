import 'package:cloud_firestore/cloud_firestore.dart';

class SubscriptionModel {
  final String uid;
  final String plan;
  final bool isPremium;
  final double pricePerMonth;
  final String status;
  final DateTime startedAt;
  final DateTime? expiresAt;

  const SubscriptionModel({
    required this.uid,
    this.plan = 'free',
    this.isPremium = false,
    this.pricePerMonth = 0,
    this.status = 'active',
    required this.startedAt,
    this.expiresAt,
  });

  factory SubscriptionModel.fromMap(Map<String, dynamic> map, String uid) {
    return SubscriptionModel(
      uid: uid,
      plan: (map['plan'] ?? 'free').toString(),
      isPremium: map['isPremium'] == true,
      pricePerMonth: ((map['pricePerMonth'] ?? 0) as num).toDouble(),
      status: (map['status'] ?? 'active').toString(),
      startedAt: _parseDate(map['startedAt']) ?? DateTime.now(),
      expiresAt: _parseDate(map['expiresAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'plan': plan,
      'isPremium': isPremium,
      'pricePerMonth': pricePerMonth,
      'status': status,
      'startedAt': startedAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}

import 'package:cloud_firestore/cloud_firestore.dart';

class ShoppingItemModel {
  final String id;
  final String uid;
  final String title;
  final String category;
  final String quantity;
  final String? recipeId;
  final bool isPurchased;
  final String partnerName;
  final String referralUrl;
  final DateTime createdAt;

  const ShoppingItemModel({
    required this.id,
    required this.uid,
    required this.title,
    this.category = 'other',
    this.quantity = '',
    this.recipeId,
    this.isPurchased = false,
    this.partnerName = 'Magnum',
    required this.referralUrl,
    required this.createdAt,
  });

  factory ShoppingItemModel.fromMap(Map<String, dynamic> map, String id) {
    return ShoppingItemModel(
      id: id,
      uid: (map['uid'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      category: (map['category'] ?? 'other').toString(),
      quantity: (map['quantity'] ?? '').toString(),
      recipeId: map['recipeId']?.toString(),
      isPurchased: map['isPurchased'] == true,
      partnerName: (map['partnerName'] ?? 'Magnum').toString(),
      referralUrl: (map['referralUrl'] ?? '').toString(),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'title': title,
      'category': category,
      'quantity': quantity,
      'recipeId': recipeId,
      'isPurchased': isPurchased,
      'partnerName': partnerName,
      'referralUrl': referralUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  ShoppingItemModel copyWith({
    String? id,
    String? uid,
    String? title,
    String? category,
    String? quantity,
    String? recipeId,
    bool? isPurchased,
    String? partnerName,
    String? referralUrl,
    DateTime? createdAt,
  }) {
    return ShoppingItemModel(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      title: title ?? this.title,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      recipeId: recipeId ?? this.recipeId,
      isPurchased: isPurchased ?? this.isPurchased,
      partnerName: partnerName ?? this.partnerName,
      referralUrl: referralUrl ?? this.referralUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}

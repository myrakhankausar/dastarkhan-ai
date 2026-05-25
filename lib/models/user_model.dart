import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String address;
  final String? avatar;
  final DateTime createdAt;
  final String preferredLanguage;
  final bool isPremium;
  final int dailyRecipesUsed;
  final int dailyScansUsed;
  final int dailyLimit;
  final int dailyScanLimit;
  final int favoritesCount;
  final DateTime? premiumActivatedAt;
  final String subscriptionType;
  final bool notificationEnabled;
  final bool biometricEnabled;
  final DateTime? lastResetDate;
  final bool emailVerified;
  final bool welcomeEmailSent;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.address = '',
    this.avatar,
    required this.createdAt,
    this.preferredLanguage = 'kk',
    this.isPremium = false,
    this.dailyRecipesUsed = 0,
    this.dailyScansUsed = 0,
    this.dailyLimit = 5,
    this.dailyScanLimit = 5,
    this.favoritesCount = 0,
    this.premiumActivatedAt,
    this.subscriptionType = 'free',
    this.notificationEnabled = true,
    this.biometricEnabled = false,
    this.lastResetDate,
    this.emailVerified = false,
    this.welcomeEmailSent = false,
  });

  String? get avatarUrl => avatar;
  int get favoritesLimit => isPremium ? 999 : 10;
  bool get canUseRecipe => isPremium || dailyRecipesUsed < dailyLimit;
  bool get canUseScan => isPremium || dailyScansUsed < dailyScanLimit;
  bool get canSaveFavorite => isPremium || favoritesCount < favoritesLimit;
  int get remainingRecipes =>
      isPremium ? 999 : (dailyLimit - dailyRecipesUsed).clamp(0, dailyLimit);
  int get remainingScans => isPremium
      ? 999
      : (dailyScanLimit - dailyScansUsed).clamp(0, dailyScanLimit);

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: (map['name'] ?? 'Пайдаланушы').toString(),
      email: (map['email'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      avatar: map['avatar']?.toString() ?? map['avatarUrl']?.toString(),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      preferredLanguage: (map['preferredLanguage'] ?? 'kk').toString(),
      isPremium: map['isPremium'] == true,
      dailyRecipesUsed: ((map['dailyRecipesUsed'] ?? 0) as num).toInt(),
      dailyScansUsed: ((map['dailyScansUsed'] ?? 0) as num).toInt(),
      dailyLimit: ((map['dailyLimit'] ?? 5) as num).toInt(),
      dailyScanLimit: ((map['dailyScanLimit'] ?? 5) as num).toInt(),
      favoritesCount: ((map['favoritesCount'] ?? 0) as num).toInt(),
      premiumActivatedAt: _parseDate(map['premiumActivatedAt']),
      subscriptionType: (map['subscriptionType'] ?? 'free').toString(),
      notificationEnabled: map['notificationEnabled'] != false,
      biometricEnabled: map['biometricEnabled'] == true,
      lastResetDate: _parseDate(map['lastResetDate']),
      emailVerified: map['emailVerified'] == true,
      welcomeEmailSent: map['welcomeEmailSent'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'address': address,
      'avatar': avatar,
      'createdAt': createdAt.toIso8601String(),
      'preferredLanguage': preferredLanguage,
      'isPremium': isPremium,
      'dailyRecipesUsed': dailyRecipesUsed,
      'dailyScansUsed': dailyScansUsed,
      'dailyLimit': dailyLimit,
      'dailyScanLimit': dailyScanLimit,
      'favoritesCount': favoritesCount,
      'premiumActivatedAt': premiumActivatedAt?.toIso8601String(),
      'subscriptionType': subscriptionType,
      'notificationEnabled': notificationEnabled,
      'biometricEnabled': biometricEnabled,
      'lastResetDate': lastResetDate?.toIso8601String(),
      'emailVerified': emailVerified,
      'welcomeEmailSent': welcomeEmailSent,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? address,
    String? avatar,
    DateTime? createdAt,
    String? preferredLanguage,
    bool? isPremium,
    int? dailyRecipesUsed,
    int? dailyScansUsed,
    int? dailyLimit,
    int? dailyScanLimit,
    int? favoritesCount,
    DateTime? premiumActivatedAt,
    String? subscriptionType,
    bool? notificationEnabled,
    bool? biometricEnabled,
    DateTime? lastResetDate,
    bool? emailVerified,
    bool? welcomeEmailSent,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      address: address ?? this.address,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      isPremium: isPremium ?? this.isPremium,
      dailyRecipesUsed: dailyRecipesUsed ?? this.dailyRecipesUsed,
      dailyScansUsed: dailyScansUsed ?? this.dailyScansUsed,
      dailyLimit: dailyLimit ?? this.dailyLimit,
      dailyScanLimit: dailyScanLimit ?? this.dailyScanLimit,
      favoritesCount: favoritesCount ?? this.favoritesCount,
      premiumActivatedAt: premiumActivatedAt ?? this.premiumActivatedAt,
      subscriptionType: subscriptionType ?? this.subscriptionType,
      notificationEnabled: notificationEnabled ?? this.notificationEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      lastResetDate: lastResetDate ?? this.lastResetDate,
      emailVerified: emailVerified ?? this.emailVerified,
      welcomeEmailSent: welcomeEmailSent ?? this.welcomeEmailSent,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}

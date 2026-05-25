import 'package:cloud_firestore/cloud_firestore.dart';

class ScanHistoryModel {
  final String id;
  final String uid;
  final String? imageUrl;
  final List<String> ingredients;
  final List<String> generatedRecipeIds;
  final String language;
  final DateTime createdAt;

  const ScanHistoryModel({
    required this.id,
    required this.uid,
    this.imageUrl,
    required this.ingredients,
    this.generatedRecipeIds = const [],
    this.language = 'kk',
    required this.createdAt,
  });

  factory ScanHistoryModel.fromMap(Map<String, dynamic> map, String id) {
    return ScanHistoryModel(
      id: id,
      uid: (map['uid'] ?? '').toString(),
      imageUrl: map['imageUrl']?.toString(),
      ingredients: List<String>.from(map['ingredients'] ?? const []),
      generatedRecipeIds: List<String>.from(
        map['generatedRecipeIds'] ?? const [],
      ),
      language: (map['language'] ?? 'kk').toString(),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'imageUrl': imageUrl,
      'ingredients': ingredients,
      'generatedRecipeIds': generatedRecipeIds,
      'language': language,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }
}

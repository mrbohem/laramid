import 'variant.dart';

class Medicine {
  final int id;
  final String name;
  final String? genericName;
  final String? manufacturer;
  final String? category;
  final String? description;
  final int? totalStock;
  final List<Variant> variants;
  final DateTime createdAt;
  final DateTime updatedAt;

  Medicine({
    required this.id,
    required this.name,
    this.genericName,
    this.manufacturer,
    this.category,
    this.description,
    this.totalStock,
    this.variants = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json['id'] as int,
      name: json['name'] as String,
      genericName: json['generic_name'] as String?,
      manufacturer: json['manufacturer'] as String?,
      category: json['category'] as String?,
      description: json['description'] as String?,
      totalStock: json['total_stock'] as int?,
      variants: json['variants'] != null
          ? (json['variants'] as List)
              .map((variant) => Variant.fromJson(variant as Map<String, dynamic>))
              .toList()
          : [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'generic_name': genericName,
      'manufacturer': manufacturer,
      'category': category,
      'description': description,
      'total_stock': totalStock,
      'variants': variants.map((variant) => variant.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // For creating new medicine (without id and timestamps)
  Map<String, dynamic> toCreateJson() {
    return {
      'name': name,
      'generic_name': genericName,
      'manufacturer': manufacturer,
      'category': category,
      'description': description,
      'variants': variants.map((variant) => variant.toCreateJson()).toList(),
    };
  }

  Medicine copyWith({
    int? id,
    String? name,
    String? genericName,
    String? manufacturer,
    String? category,
    String? description,
    int? totalStock,
    List<Variant>? variants,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      genericName: genericName ?? this.genericName,
      manufacturer: manufacturer ?? this.manufacturer,
      category: category ?? this.category,
      description: description ?? this.description,
      totalStock: totalStock ?? this.totalStock,
      variants: variants ?? this.variants,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

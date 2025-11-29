import 'batch.dart';

class Variant {
  final int id;
  final int medicineId;
  final double strengthAmount;
  final String strengthUnit;
  final String form;
  final double price;
  final String sku;
  final String? packaging;
  final bool isActive;
  final String displayName;
  final int availableStock;
  final List<Batch> batches;
  final DateTime createdAt;
  final DateTime updatedAt;

  Variant({
    required this.id,
    required this.medicineId,
    required this.strengthAmount,
    required this.strengthUnit,
    required this.form,
    required this.price,
    required this.sku,
    this.packaging,
    required this.isActive,
    required this.displayName,
    required this.availableStock,
    this.batches = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory Variant.fromJson(Map<String, dynamic> json) {
    return Variant(
      id: json['id'] as int,
      medicineId: json['medicine_id'] as int,
      strengthAmount: double.parse(json['strength_amount'].toString()),
      strengthUnit: json['strength_unit'] as String,
      form: json['form'] as String,
      price: double.parse(json['price'].toString()),
      sku: json['sku'] as String,
      packaging: json['packaging'] as String?,
      isActive: json['is_active'] as bool,
      displayName: json['display_name'] as String,
      availableStock: json['available_stock'] as int,
      batches: json['batches'] != null
          ? (json['batches'] as List)
              .map((batch) => Batch.fromJson(batch as Map<String, dynamic>))
              .toList()
          : [],
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'medicine_id': medicineId,
      'strength_amount': strengthAmount,
      'strength_unit': strengthUnit,
      'form': form,
      'price': price,
      'sku': sku,
      'packaging': packaging,
      'is_active': isActive,
      'display_name': displayName,
      'available_stock': availableStock,
      'batches': batches.map((batch) => batch.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // For creating new variant (without id and timestamps)
  Map<String, dynamic> toCreateJson() {
    return {
      'strength_amount': strengthAmount,
      'strength_unit': strengthUnit,
      'form': form,
      'price': price,
      'packaging': packaging,
    };
  }

  Variant copyWith({
    int? id,
    int? medicineId,
    double? strengthAmount,
    String? strengthUnit,
    String? form,
    double? price,
    String? sku,
    String? packaging,
    bool? isActive,
    String? displayName,
    int? availableStock,
    List<Batch>? batches,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Variant(
      id: id ?? this.id,
      medicineId: medicineId ?? this.medicineId,
      strengthAmount: strengthAmount ?? this.strengthAmount,
      strengthUnit: strengthUnit ?? this.strengthUnit,
      form: form ?? this.form,
      price: price ?? this.price,
      sku: sku ?? this.sku,
      packaging: packaging ?? this.packaging,
      isActive: isActive ?? this.isActive,
      displayName: displayName ?? this.displayName,
      availableStock: availableStock ?? this.availableStock,
      batches: batches ?? this.batches,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

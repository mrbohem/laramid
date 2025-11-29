class Batch {
  final int id;
  final String batchNumber;
  final int quantity;
  final int quantitySold;
  final int remainingQuantity;
  final DateTime expiryDate;
  final DateTime? manufacturingDate;
  final double? purchasePrice;
  final String? notes;
  final bool isExpired;
  final int daysUntilExpiry;
  final String expiryStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  Batch({
    required this.id,
    required this.batchNumber,
    required this.quantity,
    required this.quantitySold,
    required this.remainingQuantity,
    required this.expiryDate,
    this.manufacturingDate,
    this.purchasePrice,
    this.notes,
    required this.isExpired,
    required this.daysUntilExpiry,
    required this.expiryStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Batch.fromJson(Map<String, dynamic> json) {
    return Batch(
      id: json['id'] as int,
      batchNumber: json['batch_number'] as String,
      quantity: json['quantity'] as int,
      quantitySold: json['quantity_sold'] as int,
      remainingQuantity: json['remaining_quantity'] as int,
      expiryDate: DateTime.parse(json['expiry_date'] as String),
      manufacturingDate: json['manufacturing_date'] != null
          ? DateTime.parse(json['manufacturing_date'] as String)
          : null,
      purchasePrice: json['purchase_price'] != null
          ? double.parse(json['purchase_price'].toString())
          : null,
      notes: json['notes'] as String?,
      isExpired: json['is_expired'] as bool,
      daysUntilExpiry: json['days_until_expiry'] as int,
      expiryStatus: json['expiry_status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'batch_number': batchNumber,
      'quantity': quantity,
      'quantity_sold': quantitySold,
      'remaining_quantity': remainingQuantity,
      'expiry_date': expiryDate.toIso8601String().split('T')[0],
      'manufacturing_date': manufacturingDate?.toIso8601String().split('T')[0],
      'purchase_price': purchasePrice,
      'notes': notes,
      'is_expired': isExpired,
      'days_until_expiry': daysUntilExpiry,
      'expiry_status': expiryStatus,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  Batch copyWith({
    int? id,
    String? batchNumber,
    int? quantity,
    int? quantitySold,
    int? remainingQuantity,
    DateTime? expiryDate,
    DateTime? manufacturingDate,
    double? purchasePrice,
    String? notes,
    bool? isExpired,
    int? daysUntilExpiry,
    String? expiryStatus,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Batch(
      id: id ?? this.id,
      batchNumber: batchNumber ?? this.batchNumber,
      quantity: quantity ?? this.quantity,
      quantitySold: quantitySold ?? this.quantitySold,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      expiryDate: expiryDate ?? this.expiryDate,
      manufacturingDate: manufacturingDate ?? this.manufacturingDate,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      notes: notes ?? this.notes,
      isExpired: isExpired ?? this.isExpired,
      daysUntilExpiry: daysUntilExpiry ?? this.daysUntilExpiry,
      expiryStatus: expiryStatus ?? this.expiryStatus,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

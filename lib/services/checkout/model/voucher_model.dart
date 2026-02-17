class VoucherModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final String discountType;
  final double discountValue;
  final double? maxDiscount;
  final double minPurchase;
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;
  final int usedCount;
  final int? maxUsage;

  VoucherModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.discountType,
    required this.discountValue,
    this.maxDiscount,
    required this.minPurchase,
    required this.validFrom,
    required this.validUntil,
    this.isActive = true,
    this.usedCount = 0,
    this.maxUsage,
  });

  factory VoucherModel.fromJson(Map<String, dynamic> json) {
    return VoucherModel(
      id: json['id'] as String,
      code: json['code'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      discountType: json['discount_type'] as String,
      discountValue: (json['discount_value'] as num).toDouble(),
      maxDiscount: json['max_discount'] != null 
          ? (json['max_discount'] as num).toDouble() 
          : null,
      minPurchase: (json['min_purchase'] as num).toDouble(),
      validFrom: DateTime.parse(json['valid_from'] as String),
      validUntil: DateTime.parse(json['valid_until'] as String),
      isActive: json['is_active'] as bool? ?? true,
      usedCount: json['used_count'] as int? ?? 0,
      maxUsage: json['max_usage'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'description': description,
      'discount_type': discountType,
      'discount_value': discountValue,
      'max_discount': maxDiscount,
      'min_purchase': minPurchase,
      'valid_from': validFrom.toIso8601String(),
      'valid_until': validUntil.toIso8601String(),
      'is_active': isActive,
      'used_count': usedCount,
      'max_usage': maxUsage,
    };
  }

  bool get isValid {
    final now = DateTime.now();
    return isActive &&
        now.isAfter(validFrom) &&
        now.isBefore(validUntil) &&
        (maxUsage == null || usedCount < maxUsage!);
  }

  double calculateDiscount(double subtotal) {
    if (subtotal < minPurchase) return 0;

    double discount = 0;
    if (discountType == 'percentage') {
      discount = subtotal * (discountValue / 100);
      if (maxDiscount != null && discount > maxDiscount!) {
        discount = maxDiscount!;
      }
    } else if (discountType == 'fixed') {
      discount = discountValue;
    }

    return discount;
  }
}

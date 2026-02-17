class ShippingServiceModel {
  final String id;
  final String name;
  final String description;
  final String type; // 'regular' or 'cargo'
  final bool isCOD;
  final int estimatedDays;
  final String? iconUrl;

  ShippingServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.isCOD = false,
    required this.estimatedDays,
    this.iconUrl,
  });

  factory ShippingServiceModel.fromJson(Map<String, dynamic> json) {
    return ShippingServiceModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      type: json['type'] as String,
      isCOD: json['is_cod'] as bool? ?? false,
      estimatedDays: json['estimated_days'] as int,
      iconUrl: json['icon_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'is_cod': isCOD,
      'estimated_days': estimatedDays,
      if (iconUrl != null) 'icon_url': iconUrl,
    };
  }
}

class StoreShippingSettingModel {
  final String? id;
  final String storeId;
  final String shippingServiceId;
  final bool isEnabled;
  final DateTime createdAt;
  final DateTime updatedAt;
  
  // Populated from join
  final ShippingServiceModel? shippingService;

  StoreShippingSettingModel({
    this.id,
    required this.storeId,
    required this.shippingServiceId,
    this.isEnabled = false,
    required this.createdAt,
    required this.updatedAt,
    this.shippingService,
  });

  factory StoreShippingSettingModel.fromJson(Map<String, dynamic> json) {
    return StoreShippingSettingModel(
      id: json['id'] as String?,
      storeId: json['store_id'] as String,
      shippingServiceId: json['shipping_service_id'] as String,
      isEnabled: json['is_enabled'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      shippingService: json['shipping_service'] != null
          ? ShippingServiceModel.fromJson(json['shipping_service'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'store_id': storeId,
      'shipping_service_id': shippingServiceId,
      'is_enabled': isEnabled,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      if (shippingService != null) 'shipping_service': shippingService!.toJson(),
    };
  }

  StoreShippingSettingModel copyWith({
    String? id,
    String? storeId,
    String? shippingServiceId,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    ShippingServiceModel? shippingService,
  }) {
    return StoreShippingSettingModel(
      id: id ?? this.id,
      storeId: storeId ?? this.storeId,
      shippingServiceId: shippingServiceId ?? this.shippingServiceId,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      shippingService: shippingService ?? this.shippingService,
    );
  }
}

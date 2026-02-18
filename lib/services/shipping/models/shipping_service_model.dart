class ShippingServiceModel {
  final String id;
  final String code;
  final String name;
  final String provider;
  final String type;
  final String? description;
  final int estimatedDays;
  final bool isActive;
  final int displayOrder;

  ShippingServiceModel({
    required this.id,
    required this.code,
    required this.name,
    required this.provider,
    required this.type,
    this.description,
    required this.estimatedDays,
    required this.isActive,
    required this.displayOrder,
  });

  factory ShippingServiceModel.fromMap(Map<String, dynamic> map, String id) {
    return ShippingServiceModel(
      id: id,
      code: map['code'] as String? ?? '',
      name: map['name'] as String? ?? '',
      provider: map['provider'] as String? ?? '',
      type: map['type'] as String? ?? 'regular',
      description: map['description'] as String?,
      estimatedDays: map['estimated_days'] as int? ?? 2,
      isActive: map['is_active'] as bool? ?? true,
      displayOrder: map['display_order'] as int? ?? 999,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'provider': provider,
      'type': type,
      'description': description,
      'estimated_days': estimatedDays,
      'is_active': isActive,
      'display_order': displayOrder,
    };
  }

  String get displayText {
    if (description != null && description!.isNotEmpty) {
      return '$name - $description';
    }
    return name;
  }

  String get estimatedText {
    return estimatedDays == 1
        ? '1 hari'
        : '$estimatedDays hari';
  }

  @override
  String toString() {
    return 'ShippingService(id: $id, name: $name, provider: $provider)';
  }

  ShippingServiceModel copyWith({
    String? id,
    String? code,
    String? name,
    String? provider,
    String? type,
    String? description,
    int? estimatedDays,
    bool? isActive,
    int? displayOrder,
  }) {
    return ShippingServiceModel(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      provider: provider ?? this.provider,
      type: type ?? this.type,
      description: description ?? this.description,
      estimatedDays: estimatedDays ?? this.estimatedDays,
      isActive: isActive ?? this.isActive,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }
}

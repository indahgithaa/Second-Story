class ShippingOptionModel {
  final String id;
  final String sellerId;
  final String courierName;
  final String serviceName;
  final String serviceType;
  final double price;
  final int estimatedDaysMin;
  final int estimatedDaysMax;
  final String description;
  final bool isAvailable;

  ShippingOptionModel({
    required this.id,
    required this.sellerId,
    required this.courierName,
    required this.serviceName,
    required this.serviceType,
    required this.price,
    required this.estimatedDaysMin,
    required this.estimatedDaysMax,
    required this.description,
    this.isAvailable = true,
  });

  factory ShippingOptionModel.fromJson(Map<String, dynamic> json) {
    return ShippingOptionModel(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      courierName: json['courier_name'] as String,
      serviceName: json['service_name'] as String,
      serviceType: json['service_type'] as String,
      price: (json['price'] as num).toDouble(),
      estimatedDaysMin: json['estimated_days_min'] as int,
      estimatedDaysMax: json['estimated_days_max'] as int,
      description: json['description'] as String,
      isAvailable: json['is_available'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'courier_name': courierName,
      'service_name': serviceName,
      'service_type': serviceType,
      'price': price,
      'estimated_days_min': estimatedDaysMin,
      'estimated_days_max': estimatedDaysMax,
      'description': description,
      'is_available': isAvailable,
    };
  }

  String get estimatedDelivery => '$estimatedDaysMin-$estimatedDaysMax hari';
}

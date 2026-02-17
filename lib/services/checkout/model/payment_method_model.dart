class PaymentMethodModel {
  final String id;
  final String name;
  final String type;
  final String iconUrl;
  final String? accountNumber;
  final double? balance;
  final bool isActive;

  PaymentMethodModel({
    required this.id,
    required this.name,
    required this.type,
    required this.iconUrl,
    this.accountNumber,
    this.balance,
    this.isActive = true,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      iconUrl: json['icon_url'] as String,
      accountNumber: json['account_number'] as String?,
      balance: json['balance'] != null ? (json['balance'] as num).toDouble() : null,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'icon_url': iconUrl,
      'account_number': accountNumber,
      'balance': balance,
      'is_active': isActive,
    };
  }
}

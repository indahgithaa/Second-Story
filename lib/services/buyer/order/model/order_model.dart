import 'package:second_story/services/shared/book/model/book_model.dart';
import 'package:second_story/services/buyer/checkout/model/shipping_address_model.dart';

enum OrderStatus {
  ordered('Dipesan'),
  packing('Dikemas'),
  shipped('Dikirim'),
  completed('Selesai'),
  cancelled('Dibatalkan');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromString(String status) {
    switch (status.toLowerCase()) {
      case 'ordered':
        return OrderStatus.ordered;
      case 'confirmed':
      case 'packing':
        return OrderStatus.packing;
      case 'shipped':
        return OrderStatus.shipped;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.ordered;
    }
  }
}

class OrderItemModel {
  final String id;
  final BookModel book;
  final int quantity;
  final double price;

  OrderItemModel({
    required this.id,
    required this.book,
    required this.quantity,
    required this.price,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as String,
      book: BookModel.fromJson(json['book'] as Map<String, dynamic>),
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book': book.toJson(),
      'quantity': quantity,
      'price': price,
    };
  }

  double get subtotal => price * quantity;
}

class OrderModel {
  final String id;
  final String orderNumber;
  final String userId;
  final String sellerId;
  final String? sellerName;
  final String? sellerAvatar;
  final OrderStatus status;
  final OrderItemModel item;
  final ShippingAddressModel? shippingAddress;
  final String? shippingMethod;
  final double shippingCost;
  final String? paymentMethod;
  final double subtotal;
  final double serviceFee;
  final double discount;
  final double total;
  final String? messageForSeller;
  final String? voucherId;
  final String? voucherCode;
  final String? cancellationReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final DateTime? cancelledAt;
  final String? trackingNumber;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.userId,
    required this.sellerId,
    this.sellerName,
    this.sellerAvatar,
    required this.status,
    required this.item,
    this.shippingAddress,
    this.shippingMethod,
    required this.shippingCost,
    this.paymentMethod,
    required this.subtotal,
    required this.serviceFee,
    required this.discount,
    required this.total,
    this.messageForSeller,
    this.voucherId,
    this.voucherCode,
    this.cancellationReason,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.cancelledAt,
    this.trackingNumber,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String? ?? '',
      userId: json['user_id'] as String,
      sellerId: json['seller_id'] as String,
      sellerName: json['seller_name'] as String?,
      sellerAvatar: json['seller_avatar'] as String?,
      status: OrderStatus.fromString(json['status'] as String),
      item: OrderItemModel.fromJson(json['item'] as Map<String, dynamic>),
      shippingAddress: json['shipping_address'] != null
          ? ShippingAddressModel.fromJson(
              json['shipping_address'] as Map<String, dynamic>)
          : null,
      shippingMethod: json['shipping_method'] as String?,
      shippingCost: (json['shipping_cost'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String?,
      subtotal: (json['subtotal'] as num).toDouble(),
      serviceFee: (json['service_fee'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      total: (json['total'] as num).toDouble(),
      messageForSeller: json['message_for_seller'] as String?,
      voucherId: json['voucher_id'] as String?,
      voucherCode: json['voucher_code'] as String?,
      cancellationReason: json['cancellation_reason'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      cancelledAt: json['cancelled_at'] != null
          ? DateTime.parse(json['cancelled_at'] as String)
          : null,
      trackingNumber: json['tracking_number'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'user_id': userId,
      'seller_id': sellerId,
      'seller_name': sellerName,
      'seller_avatar': sellerAvatar,
      'status': status.name,
      'item': item.toJson(),
      'shipping_address': shippingAddress?.toJson(),
      'shipping_method': shippingMethod,
      'shipping_cost': shippingCost,
      'payment_method': paymentMethod,
      'subtotal': subtotal,
      'service_fee': serviceFee,
      'discount': discount,
      'total': total,
      'message_for_seller': messageForSeller,
      'voucher_id': voucherId,
      'voucher_code': voucherCode,
      'cancellation_reason': cancellationReason,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'cancelled_at': cancelledAt?.toIso8601String(),
      'tracking_number': trackingNumber,
    };
  }

  OrderModel copyWith({
    String? id,
    String? orderNumber,
    String? userId,
    String? sellerId,
    String? sellerName,
    String? sellerAvatar,
    OrderStatus? status,
    OrderItemModel? item,
    ShippingAddressModel? shippingAddress,
    String? shippingMethod,
    double? shippingCost,
    String? paymentMethod,
    double? subtotal,
    double? serviceFee,
    double? discount,
    double? total,
    String? messageForSeller,
    String? voucherId,
    String? voucherCode,
    String? cancellationReason,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    DateTime? cancelledAt,
    String? trackingNumber,
  }) {
    return OrderModel(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      userId: userId ?? this.userId,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      sellerAvatar: sellerAvatar ?? this.sellerAvatar,
      status: status ?? this.status,
      item: item ?? this.item,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      shippingMethod: shippingMethod ?? this.shippingMethod,
      shippingCost: shippingCost ?? this.shippingCost,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      subtotal: subtotal ?? this.subtotal,
      serviceFee: serviceFee ?? this.serviceFee,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      messageForSeller: messageForSeller ?? this.messageForSeller,
      voucherId: voucherId ?? this.voucherId,
      voucherCode: voucherCode ?? this.voucherCode,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      trackingNumber: trackingNumber ?? this.trackingNumber,
    );
  }
}

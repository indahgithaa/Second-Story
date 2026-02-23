import 'package:second_story/services/shared/book/model/book_model.dart';

class CheckoutItemModel {
  final String id;
  final BookModel book;
  final int quantity;
  final double price;
  final String? messageForSeller;

  CheckoutItemModel({
    required this.id,
    required this.book,
    this.quantity = 1,
    required this.price,
    this.messageForSeller,
  });

  factory CheckoutItemModel.fromJson(Map<String, dynamic> json) {
    return CheckoutItemModel(
      id: json['id'] as String,
      book: BookModel.fromJson(json['book'] as Map<String, dynamic>),
      quantity: json['quantity'] as int? ?? 1,
      price: (json['price'] as num).toDouble(),
      messageForSeller: json['message_for_seller'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book': book.toJson(),
      'quantity': quantity,
      'price': price,
      'message_for_seller': messageForSeller,
    };
  }

  double get subtotal => price * quantity;
}

import '../services/checkout/model/voucher_model.dart';

class PaymentCalculationUtil {
  // Calculate subtotal from items
  static double calculateSubtotal(List<Map<String, dynamic>> items) {
    return items.fold(0.0, (sum, item) {
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final quantity = (item['quantity'] as int?) ?? 1;
      return sum + (price * quantity);
    });
  }

  // Calculate shipping cost
  static double calculateShippingCost(double baseShippingCost, {VoucherModel? voucher, double? subtotal}) {
    if (voucher != null && voucher.discountType == 'shipping') {
      if (subtotal != null && subtotal >= voucher.minPurchase) {
        final discount = baseShippingCost * (voucher.discountValue / 100);
        final maxDiscount = voucher.maxDiscount ?? baseShippingCost;
        final appliedDiscount = discount > maxDiscount ? maxDiscount : discount;
        return baseShippingCost - appliedDiscount;
      }
    }
    return baseShippingCost;
  }

  // Calculate discount from voucher
  static double calculateDiscount(double subtotal, VoucherModel? voucher) {
    if (voucher == null) return 0.0;
    
    if (subtotal < voucher.minPurchase) return 0.0;

    double discount = 0.0;
    if (voucher.discountType == 'percentage') {
      discount = subtotal * (voucher.discountValue / 100);
      if (voucher.maxDiscount != null && discount > voucher.maxDiscount!) {
        discount = voucher.maxDiscount!;
      }
    } else if (voucher.discountType == 'fixed') {
      discount = voucher.discountValue;
    }

    return discount;
  }

  // Calculate service fee (biaya layanan)
  static double calculateServiceFee(double subtotal) {
    // Usually 1-2% of subtotal or fixed amount
    // For simplicity, using fixed Rp1.000
    return 1000.0;
  }

  // Calculate total payment
  static double calculateTotal({
    required double subtotal,
    required double shippingCost,
    required double serviceFee,
    double discount = 0.0,
  }) {
    return subtotal + shippingCost + serviceFee - discount;
  }

  // Comprehensive calculation
  static Map<String, double> calculatePaymentBreakdown({
    required List<Map<String, dynamic>> items,
    required double shippingCost,
    VoucherModel? voucher,
  }) {
    final subtotal = calculateSubtotal(items);
    final serviceFee = calculateServiceFee(subtotal);
    
    double discount = 0.0;
    double finalShippingCost = shippingCost;

    if (voucher != null) {
      if (voucher.discountType == 'shipping') {
        finalShippingCost = calculateShippingCost(shippingCost, voucher: voucher, subtotal: subtotal);
        discount = shippingCost - finalShippingCost;
      } else {
        discount = calculateDiscount(subtotal, voucher);
      }
    }

    final total = calculateTotal(
      subtotal: subtotal,
      shippingCost: finalShippingCost,
      serviceFee: serviceFee,
      discount: voucher != null && voucher.discountType != 'shipping' ? discount : 0,
    );

    return {
      'subtotal': subtotal,
      'shipping': finalShippingCost,
      'serviceFee': serviceFee,
      'discount': discount,
      'total': total,
    };
  }
}

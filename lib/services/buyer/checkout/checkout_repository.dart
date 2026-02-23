import 'package:dartz/dartz.dart';
import 'package:second_story/services/shared/lib/model/error_response.dart';
import 'checkout_data_source.dart';
import 'model/shipping_address_model.dart';
import 'model/shipping_option_model.dart';
import 'model/payment_method_model.dart';
import 'model/voucher_model.dart';

class CheckoutRepository {
  final CheckoutDataSource _dataSource;

  CheckoutRepository(this._dataSource);

  Future<Either<ErrorResponse, ShippingAddressModel>> getDefaultAddress() async {
    return await _dataSource.getDefaultAddress();
  }

  Future<Either<ErrorResponse, List<ShippingAddressModel>>> getUserAddresses() async {
    return await _dataSource.getUserAddresses();
  }

  Future<Either<ErrorResponse, List<ShippingAddressModel>>> getShippingAddresses() async {
    return await _dataSource.getUserAddresses();
  }

  Future<Either<ErrorResponse, List<ShippingOptionModel>>> getShippingOptions(String sellerId) async {
    return await _dataSource.getShippingOptions(sellerId);
  }

  Future<Either<ErrorResponse, List<PaymentMethodModel>>> getPaymentMethods() async {
    return await _dataSource.getPaymentMethods();
  }

  Future<Either<ErrorResponse, List<VoucherModel>>> getAvailableVouchers() async {
    return await _dataSource.getAvailableVouchers();
  }

  Future<Either<ErrorResponse, VoucherModel>> validateVoucherCode(String code) async {
    return await _dataSource.validateVoucherCode(code);
  }

  Future<Either<ErrorResponse, String>> createOrder({
    required String addressId,
    required String shippingOptionId,
    required String paymentMethodId,
    required Map<String, dynamic> orderData,
  }) async {
    return await _dataSource.createOrder(
      addressId: addressId,
      shippingOptionId: shippingOptionId,
      paymentMethodId: paymentMethodId,
      orderData: orderData,
    );
  }
}

import 'package:get_it/get_it.dart';
import '../services/book/book_data_source.dart';
import '../services/home/home_data_source.dart';
import '../services/profile/profile_data_source.dart';
import '../services/checkout/checkout_data_source.dart';
import '../services/seller/seller_data_source.dart';
import '../services/order/order_data_source.dart';
import '../services/seller/order/seller_order_data_source.dart';
import '../services/seller/product/seller_product_data_source.dart';
import '../services/report/report_data_source.dart';

void initDataSourcesModule(GetIt locator) {
  locator.registerLazySingleton<BookDataSource>(() => BookDataSource());
  locator.registerLazySingleton<ProfileDataSource>(
    () => ProfileDataSource(
      firebaseAuth: locator(),
      firestore: locator(),
    ),
  );
  locator.registerLazySingleton<CheckoutDataSource>(() => CheckoutDataSource());
  locator.registerLazySingleton<SellerDataSource>(() => SellerDataSource());
  locator.registerLazySingleton<OrderDataSource>(() => OrderDataSource());
  locator.registerLazySingleton<SellerOrderDataSource>(() => SellerOrderDataSource());
  locator.registerLazySingleton<SellerProductDataSource>(() => SellerProductDataSource());
  locator.registerLazySingleton<ReportDataSource>(() => ReportDataSource());
}

void initHomeDataSource(GetIt locator) {
  locator.registerLazySingleton<HomeDataSource>(() => HomeDataSource(locator()));
}

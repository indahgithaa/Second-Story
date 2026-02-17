import 'package:get_it/get_it.dart';
import '../services/book/book_data_source.dart';
import '../services/home/home_data_source.dart';
import '../services/profile/profile_data_source.dart';
import '../services/checkout/checkout_data_source.dart';
import '../services/seller/seller_data_source.dart';
import '../services/order/order_data_source.dart';

void initDataSourcesModule(GetIt locator) {
  locator.registerLazySingleton<BookDataSource>(() => BookDataSource());
  locator.registerLazySingleton<ProfileDataSource>(() => ProfileDataSource());
  locator.registerLazySingleton<CheckoutDataSource>(() => CheckoutDataSource());
  locator.registerLazySingleton<SellerDataSource>(() => SellerDataSource());
  locator.registerLazySingleton<OrderDataSource>(() => OrderDataSource());
}

void initHomeDataSource(GetIt locator) {
  locator.registerLazySingleton<HomeDataSource>(() => HomeDataSource(locator()));
}

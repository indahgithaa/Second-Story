import 'package:get_it/get_it.dart';
import '../services/book/book_data_source.dart';
import '../services/home/home_data_source.dart';
import '../services/profile/profile_data_source.dart';
import '../services/checkout/checkout_data_source.dart';

void initDataSourcesModule(GetIt locator) {
  locator.registerLazySingleton<BookDataSource>(() => BookDataSource());
  locator.registerLazySingleton<ProfileDataSource>(() => ProfileDataSource());
  locator.registerLazySingleton<CheckoutDataSource>(() => CheckoutDataSource());
}

void initHomeDataSource(GetIt locator) {
  locator.registerLazySingleton<HomeDataSource>(() => HomeDataSource(locator()));
}

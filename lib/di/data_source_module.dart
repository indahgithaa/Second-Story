import 'package:get_it/get_it.dart';
import '../services/home/home_data_source.dart';
import '../services/profile/profile_data_source.dart';

void initDataSourcesModule(GetIt locator) {
  locator.registerLazySingleton<HomeDataSource>(() => HomeDataSource());
  locator.registerLazySingleton<ProfileDataSource>(() => ProfileDataSource());
}

import 'package:get_it/get_it.dart';
import '../services/book/book_repository.dart';
import 'data_source_module.dart';
import 'repository_module.dart';

final locator = GetIt.instance;

Future<void> init() async {
  initDataSourcesModule(locator);
  
  locator.registerLazySingleton(() => BookRepository(locator()));
  
  initHomeDataSource(locator);
  
  initRepositoriesModule(locator);
}

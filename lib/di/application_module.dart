import 'package:get_it/get_it.dart';
import 'data_source_module.dart';
import 'repository_module.dart';

final locator = GetIt.instance;

Future<void> init() async {
  initDataSourcesModule(locator);
  initRepositoriesModule(locator);
}

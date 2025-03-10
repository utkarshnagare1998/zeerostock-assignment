import 'environment_config/app_loader.dart';
import 'environment_config/env_paths.dart';
import 'main.dart';

void main() async {
  AppLoader appLoader = AppLoader();
  appLoader.loadApp(EnvPaths.path_prod);
}
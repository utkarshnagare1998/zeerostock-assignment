import 'package:get_it/get_it.dart';
import 'package:office_book_app/features/profile/repo/profile_repo.dart';
import '../features/bottom_nav_bar/repo/bottom_bar_repo.dart';
import '../features/configuration/repo/configuration_repo.dart';
import 'networks/app_interceptor.dart';
import 'networks/end_point.dart';
import 'networks/network_service.dart';

GetIt getIt = GetIt.instance;
void initDependencyLocator() {
  getIt
    ..registerLazySingleton<AppInterceptor>(() => AppInterceptor(EndPoint.appBaseUrl))
    ..registerLazySingleton<NetworkService>(() => NetworkService())
    ..registerLazySingleton<BottomRepo>(() => BottomRepoImpl())
    ..registerLazySingleton<IConfigurationRepo>(() => ConfigurationRepo())
    ..registerLazySingleton<IProfileRepo>(()=> ProfileRepo());

}

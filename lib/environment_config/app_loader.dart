// import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
// import 'package:oktoast/oktoast.dart';

// import '../features/auth/controllers/auth_controller.dart';
import '../utils/dependency_locator.dart';
import '../utils/navigation/route_manager.dart';
// import '../utils/services/app_state_service.dart';
// import '../utils/theme/app_theme_config/app_colors.dart';
// import '../utils/theme/app_theme_config/app_theme.dart';

class AppLoader {
  void loadApp(String path) async {
    await dotenv.load(fileName: path);
    await GetStorage.init();
    WidgetsFlutterBinding.ensureInitialized();
    // await _preInit();
    // runApp(DevicePreview(enabled: false, builder: (context) => const MyApp()));
  }
}

// Future<void> _preInit() async {
//   initDependencyLocator();
//   SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
//     statusBarColor: AppColors.transparent,
//   ));
//   Get.put(AppStateService(), permanent: true);
//
//   Get.lazyPut(() => AuthController());
//
//   await getIt.allReady();
// }
//
// class MyApp extends StatefulWidget {
//   const MyApp({super.key});
//
//   @override
//   State<MyApp> createState() => _MyAppState();
// }
//
// class _MyAppState extends State<MyApp> {
//   late AppRouter appRouter;
//   @override
//   void initState() {
//     final appStateService = Get.find<AppStateService>();
//     appRouter = AppRouter(appStateService);
//     super.initState();
//   }
//
//   final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
//       GlobalKey<ScaffoldMessengerState>();
//   @override
//   Widget build(BuildContext context) {
//     return OKToast(
//       child: SafeArea(
//         top: false,
//         child: GestureDetector(
//           onTap: () {
//             scaffoldMessengerKey.currentState?.hideCurrentSnackBar();
//             // UnFocus the current focus node to close the keyboard
//             FocusScope.of(context).requestFocus(FocusNode());
//           },
//           child: MaterialApp.router(
//             builder: DevicePreview.appBuilder,
//             locale: DevicePreview.locale(context),
//             scaffoldMessengerKey: scaffoldMessengerKey,
//             debugShowCheckedModeBanner: false,
//             title: 'Candidate',
//             theme: AppTheme.violetEdgeTheme,
//             routerDelegate: appRouter.router.routerDelegate,
//             routeInformationParser: appRouter.router.routeInformationParser,
//             routeInformationProvider: appRouter.router.routeInformationProvider,
//           ),
//         ),
//       ),
//     );
//   }
// }

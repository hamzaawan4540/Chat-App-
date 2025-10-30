import 'package:flutter/material.dart';
import 'package:fully_chat_app/services/alert_services.dart';
import 'package:fully_chat_app/services/auth_services.dart';
import 'package:fully_chat_app/services/database_service.dart';
import 'package:fully_chat_app/services/media_service.dart';
import 'package:fully_chat_app/services/navigation_service.dart';
import 'package:fully_chat_app/utils.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';


final GetIt getIt = GetIt.instance;

void main() async {
  await setup();
  runApp(MyApp());
}

Future<void> setup() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupFirebase();
  await registerServices();
}

Future<void> registerServices() async {
  getIt.registerSingleton<NavigationService>(NavigationService());
  getIt.registerSingleton<AuthServices>(AuthServices());
  getIt.registerLazySingleton<AlertServices>(() => AlertServices());
  getIt.registerLazySingleton<MediaService>(() => MediaService());
  getIt.registerLazySingleton<DatabaseService>(() => DatabaseService());

}

class MyApp extends StatelessWidget {
  final GetIt _getIt = GetIt.instance;

  late NavigationService _navigationService;
  late AuthServices _authServices;

  MyApp({super.key}) {
    _navigationService = _getIt.get<NavigationService>();
    _authServices = _getIt.get<AuthServices>();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigationService.navigatorKey,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        textTheme: GoogleFonts.montserratTextTheme(),
      ),
      initialRoute: _authServices.user != null ? "/home" : "/login",
      routes: _navigationService.routes,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'controllers/auth_controller.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/list_screen.dart';
import 'screens/detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('en_US', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SpaceFlight App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6C63FF)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),

      // ── Register AuthController globally (permanent = stays alive forever) ─
      initialBinding: BindingsBuilder(() {
        Get.put(AuthController(), permanent: true);
      }),

      // ── Named routes ────────────────────────────────────────────────────────
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash',    page: () => const SplashScreen()),
        GetPage(name: '/login',     page: () => const LoginScreen()),
        GetPage(name: '/register',  page: () => const RegisterScreen()),
        GetPage(name: '/home',      page: () => const HomeScreen()),
        GetPage(name: '/list',      page: () => const ListScreen()),
        GetPage(name: '/detail',    page: () => const DetailScreen()),
      ],
    );
  }
}

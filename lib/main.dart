import 'package:eco_steps/controllers/app_controller.dart';
import 'package:eco_steps/screens/dashboard_screen.dart';
import 'package:eco_steps/screens/eco_guides.dart';
import 'package:eco_steps/screens/home_screen.dart';
import 'package:eco_steps/screens/leader_board_screen.dart';
import 'package:eco_steps/screens/login_screen.dart';
import 'package:eco_steps/screens/profile_screen.dart';
import 'package:eco_steps/services/tips_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // Initialize services
  final tipsService = TipsService();
  // Register app controller
  Get.put(AppController(tipsService: tipsService));
  // Load initial data
  await Get.find<AppController>().load();
  runApp(const EcoStepsApp());
}

class EcoStepsApp extends StatelessWidget {
  const EcoStepsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'EcoSteps',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      getPages: [
        GetPage(
          name: LoginScreen.route,
          page: () => const LoginScreen(),
        ),
        GetPage(
          name: HomeScreen.route,
          page: () => const HomeScreen(),
        ),
        GetPage(
          name: DashboardScreen.route,
          page: () => const DashboardScreen(),
        ),
        GetPage(
          name: EcoGuidesScreen.route,
          page: () => const EcoGuidesScreen(),
        ),
        GetPage(
          name: LeaderBoardScreen.route,
          page: () => const LeaderBoardScreen(),
        ),
        GetPage(
          name: ProfileScreen.route,
          page: () => const ProfileScreen(),
        ),
      ],
      home: const AppRoot(),
    );
  }
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AppController>(
      builder: (controller) {
        // Show loading screen while initializing
        if (!controller.initialized) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.green),
                  SizedBox(height: 16),
                  Text('Loading EcoSteps...'),
                ],
              ),
            ),
          );
        }

        // Show login if no user, otherwise show home
        return controller.user == null
            ? const LoginScreen()
            : const HomeScreen();
      },
    );
  }
}

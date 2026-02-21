import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mobileapp/view/auth/register/signup.dart';
import 'package:mobileapp/controller/auth_controller.dart';
import 'view/onboarding/onboarding.dart';
import 'view/auth/login/login.dart';
import 'view/dashboard/dashboard_screen.dart';
import 'view/expense/add_expense_screen.dart';
import 'view/groups/groups_screen.dart';
import 'view/analytics/analytics_screen.dart';
import 'view/settings/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  // Register AuthController permanently
  Get.put(AuthController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final initialRoute = authController.isLoggedIn ? '/dashboard' : '/onboarding';

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartSplit',
      initialRoute: initialRoute,
      getPages: [
        GetPage(name: '/onboarding', page: () => const OnboardingScreen()),
        GetPage(name: '/signup', page: () => const SignupScreen()),
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/dashboard', page: () => const DashboardScreen()),
        GetPage(name: '/add-expense', page: () => const AddExpenseScreen()),
        GetPage(name: '/groups', page: () => const GroupsScreen()),
        GetPage(name: '/analytics', page: () => const AnalyticsScreen()),
        GetPage(name: '/settings', page: () => const SettingsScreen()),
      ],
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: const Color(0xFFD4C857),
      ),
    );
  }
}

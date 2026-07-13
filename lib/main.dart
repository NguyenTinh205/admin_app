// lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/di/injection.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/controllers/auth_controller.dart';
import 'features/dashboard/presentation/controllers/dashboard_controller.dart';
import 'features/members/presentation/controllers/members_controller.dart';
import 'features/staffs/presentation/controllers/staffs_controller.dart';
import 'features/point_rules/presentation/controllers/point_rules_controller.dart';
import 'features/rewards/presentation/controllers/rewards_controller.dart';
import 'features/settings/presentation/controllers/settings_controller.dart';
import 'features/invoices/presentation/controllers/invoice_controller.dart';

void main() async {
  // Đảm bảo Flutter Binding được khởi tạo
  WidgetsFlutterBinding.ensureInitialized();
  
  // Khởi tạo Dependency Injection (GetIt)
  await setupLocator();

  // Kiểm tra và khôi phục phiên đăng nhập trước khi chạy app để tránh nhấp nháy UI
  final authController = locator<AuthController>();
  await authController.checkAuthStatus();
  final bool isLoggedIn = authController.isAuthenticated;

  // Khởi chạy ứng dụng
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthController>.value(
          value: authController,
        ),
        ChangeNotifierProvider<DashboardController>(
          create: (_) => locator<DashboardController>(),
        ),
        ChangeNotifierProvider<MembersController>(
          create: (_) => locator<MembersController>(),
        ),
        ChangeNotifierProvider<StaffsController>(
          create: (_) => locator<StaffsController>(),
        ),
        ChangeNotifierProvider<PointRulesController>(
          create: (_) => locator<PointRulesController>(),
        ),
        ChangeNotifierProvider<RewardsController>(
          create: (_) => locator<RewardsController>(),
        ),
        ChangeNotifierProvider<SettingsController>(
          create: (_) => locator<SettingsController>()..loadSettings(),
        ),
        ChangeNotifierProvider<InvoiceController>(
          create: (_) => locator<InvoiceController>(),
        ),
      ],
      child: AdminApp(isLoggedIn: isLoggedIn),
    ),
  );
}

class AdminApp extends StatelessWidget {
  final bool isLoggedIn;
  
  const AdminApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    // Watch settingsController để chuyển đổi Theme động giữa Sáng/Tối
    final settingsController = context.watch<SettingsController>();

    return MaterialApp(
      title: 'Admin Dashboard App',
      debugShowCheckedModeBanner: false,
      
      // Cấu hình Giao diện
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settingsController.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // Cấu hình Định tuyến (Routing)
      initialRoute: isLoggedIn ? AppRoutes.shell : AppRoutes.login,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}

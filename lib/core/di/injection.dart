// lib/core/di/injection.dart

import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../network/api_client.dart';
import '../storage/secure_storage_helper.dart';
import '../services/storage_service.dart';

// Đăng ký features repositories, data sources và controllers
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';

import '../../features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import '../../features/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/dashboard/presentation/controllers/dashboard_controller.dart';
import '../../features/members/data/datasources/members_remote_data_source.dart';
import '../../features/members/data/repositories/members_repository_impl.dart';
import '../../features/members/domain/repositories/members_repository.dart';
import '../../features/members/presentation/controllers/members_controller.dart';
import '../../features/staffs/data/datasources/staffs_remote_data_source.dart';
import '../../features/staffs/data/repositories/staffs_repository_impl.dart';
import '../../features/staffs/presentation/controllers/staffs_controller.dart';
import '../../features/point_rules/presentation/controllers/point_rules_controller.dart';
import '../../features/point_rules/data/datasources/point_configs_remote_data_source.dart';
import '../../features/point_rules/data/repositories/point_configs_repository_impl.dart';
import '../../features/point_rules/data/datasources/tiers_remote_data_source.dart';
import '../../features/point_rules/data/repositories/tiers_repository_impl.dart';
import '../../features/rewards/data/datasources/vouchers_remote_data_source.dart';
import '../../features/rewards/data/repositories/vouchers_repository_impl.dart';
import '../../features/rewards/presentation/controllers/rewards_controller.dart';
import '../../features/settings/presentation/controllers/settings_controller.dart';

// Invoices Module
import '../../features/invoices/data/datasources/invoice_remote_data_source.dart';
import '../../features/invoices/data/repositories/invoice_repository_impl.dart';
import '../../features/invoices/domain/repositories/invoice_repository.dart';
import '../../features/invoices/presentation/controllers/invoice_controller.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  // ==========================================
  // 1. External & Core
  // ==========================================
  
  // Flutter Secure Storage
  locator.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
      webOptions: WebOptions(
        dbName: 'admin_app_db',
        publicKey: 'admin_app_encryption_key',
      ),
    ),
  );

  // Secure Storage Helper
  locator.registerLazySingleton<SecureStorageHelper>(
    () => SecureStorageHelper(locator<FlutterSecureStorage>()),
  );

  // Storage Service
  locator.registerLazySingleton<StorageService>(
    () => StorageService(locator<SecureStorageHelper>()),
  );

  // Dio
  locator.registerLazySingleton<Dio>(() => Dio());

  // Api Client
  locator.registerLazySingleton<ApiClient>(
    () => ApiClient(locator<Dio>(), locator<SecureStorageHelper>()),
  );

  // ==========================================
  // 2. Features - Auth
  // ==========================================
  
  // Data Source
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(locator<ApiClient>()),
  );

  // Repository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      locator<AuthRemoteDataSource>(),
      locator<SecureStorageHelper>(),
    ),
  );

  // Presentation Controller
  locator.registerLazySingleton<AuthController>(
    () => AuthController(locator<AuthRepository>()),
  );

  // ==========================================
  // 3. Features - Other Modules
  // ==========================================
  
  // Dashboard
  locator.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(locator<ApiClient>()),
  );
  locator.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(locator<DashboardRemoteDataSource>()),
  );
  locator.registerLazySingleton<DashboardController>(
    () => DashboardController(locator<DashboardRepository>()),
  );

  // Members Management
  locator.registerLazySingleton<MembersRemoteDataSource>(
    () => MembersRemoteDataSourceImpl(locator<ApiClient>()),
  );
  locator.registerLazySingleton<MembersRepository>(
    () => MembersRepositoryImpl(locator<MembersRemoteDataSource>()),
  );
  locator.registerLazySingleton<MembersController>(
    () => MembersController(locator<MembersRepository>()),
  );

  // Staffs Data Sources & Repositories
  locator.registerLazySingleton<StaffsRemoteDataSource>(
    () => StaffsRemoteDataSourceImpl(locator<ApiClient>()),
  );
  locator.registerLazySingleton<StaffsRepository>(
    () => StaffsRepositoryImpl(locator<StaffsRemoteDataSource>()),
  );

  // Staffs Management Controller
  locator.registerLazySingleton<StaffsController>(
    () => StaffsController(locator<StaffsRepository>()),
  );

  // Point Rules Configuration
  locator.registerLazySingleton<PointConfigsRemoteDataSource>(
    () => PointConfigsRemoteDataSourceImpl(locator<ApiClient>()),
  );
  locator.registerLazySingleton<PointConfigsRepository>(
    () => PointConfigsRepositoryImpl(locator<PointConfigsRemoteDataSource>()),
  );
  locator.registerLazySingleton<TiersRemoteDataSource>(
    () => TiersRemoteDataSourceImpl(locator<ApiClient>()),
  );
  locator.registerLazySingleton<TiersRepository>(
    () => TiersRepositoryImpl(locator<TiersRemoteDataSource>()),
  );
  locator.registerLazySingleton<PointRulesController>(
    () => PointRulesController(
      locator<PointConfigsRepository>(),
      locator<TiersRepository>(),
    ),
  );

  // Vouchers Data Source & Repositories
  locator.registerLazySingleton<VouchersRemoteDataSource>(
    () => VouchersRemoteDataSourceImpl(locator<ApiClient>()),
  );
  locator.registerLazySingleton<VouchersRepository>(
    () => VouchersRepositoryImpl(locator<VouchersRemoteDataSource>()),
  );

  // Rewards Management
  locator.registerLazySingleton<RewardsController>(
    () => RewardsController(locator<VouchersRepository>()),
  );

  // Settings
  locator.registerLazySingleton<SettingsController>(
    () => SettingsController(locator<StorageService>()),
  );

  // Invoices Injection
  locator.registerLazySingleton<InvoiceRemoteDataSource>(
    () => InvoiceRemoteDataSourceImpl(locator<ApiClient>()),
  );
  locator.registerLazySingleton<InvoiceRepository>(
    () => InvoiceRepositoryImpl(locator<InvoiceRemoteDataSource>()),
  );
  locator.registerLazySingleton<InvoiceController>(
    () => InvoiceController(locator<InvoiceRepository>()),
  );
}

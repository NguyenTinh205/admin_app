// lib/features/dashboard/presentation/controllers/dashboard_controller.dart

import 'package:flutter/material.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/entities/revenue_report_entity.dart';
import '../../domain/entities/overview_report_entity.dart';

class DashboardStat {
  final String title;
  final String value;
  final double changePercentage; // Ví dụ: +12.5% hoặc -2.3%
  final IconData icon;
  final Color color;

  DashboardStat({
    required this.title,
    required this.value,
    required this.changePercentage,
    required this.icon,
    required this.color,
  });
}

class DashboardController extends ChangeNotifier {
  final DashboardRepository _dashboardRepository;

  DashboardController(this._dashboardRepository);

  bool _isLoading = false;
  String? _errorMessage;
  List<DashboardStat> _stats = [];
  List<RevenueReportEntity> _revenueTodayData = [];
  List<RevenueReportEntity> _revenue7DaysData = [];
  List<RevenueReportEntity> _revenue30DaysData = [];
  List<RevenueReportEntity> _revenue12MonthsData = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<DashboardStat> get stats => _stats;
  List<RevenueReportEntity> get revenueTodayData => _revenueTodayData;
  List<RevenueReportEntity> get revenue7DaysData => _revenue7DaysData;
  List<RevenueReportEntity> get revenue30DaysData => _revenue30DaysData;
  List<RevenueReportEntity> get revenue12MonthsData => _revenue12MonthsData;

  bool _isOverviewLoading = false;
  bool _isRevenue7DaysLoading = false;
  bool _isRevenue30DaysLoading = false;
  bool _isRevenue12MonthsLoading = false;

  bool get isOverviewLoading => _isOverviewLoading;
  bool get isRevenue7DaysLoading => _isRevenue7DaysLoading;
  bool get isRevenue30DaysLoading => _isRevenue30DaysLoading;
  bool get isRevenue12MonthsLoading => _isRevenue12MonthsLoading;

  // Lấy các ngày mốc thời gian
  String _getTodayStr(DateTime now) =>
      "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

  /// 1. Tải dữ liệu tổng quan và doanh thu ngày hôm nay (Gọi đầu tiên khi vào Dashboard)
  Future<void> loadOverviewData() async {
    if (_isOverviewLoading) return;
    _isOverviewLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final todayStr = _getTodayStr(now);

      // Chỉ gọi overview và doanh thu hôm nay
      final results = await Future.wait([
        _dashboardRepository.getOverviewReport().catchError((e) {
          debugPrint('Lỗi overview: $e');
          return OverviewReportEntity(
            totalRevenue: 0,
            totalOrders: 0,
            totalMembers: 0,
            totalVouchersRedeemed: 0,
          );
        }),
        _dashboardRepository
            .getRevenueReport(startDate: todayStr, endDate: todayStr)
            .catchError((e) {
              debugPrint('Lỗi revenueToday: $e');
              return <RevenueReportEntity>[];
            }),
      ]);

      final report = results[0] as OverviewReportEntity;
      _revenueTodayData = List<RevenueReportEntity>.from(
        results[1] as Iterable,
      );

      final formattedRevenue = report.totalRevenue.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );

      _stats = [
        DashboardStat(
          title: 'Tổng Doanh Thu',
          value: '$formattedRevenue đ',
          changePercentage: 0.0,
          icon: Icons.attach_money_outlined,
          color: Colors.green,
        ),
        DashboardStat(
          title: 'Tổng Thành Viên',
          value: '${report.totalMembers}',
          changePercentage: 0.0,
          icon: Icons.people_outline,
          color: Colors.indigo,
        ),
        DashboardStat(
          title: 'Tổng Đơn Hàng',
          value: '${report.totalOrders}',
          changePercentage: 0.0,
          icon: Icons.shopping_bag_outlined,
          color: Colors.orange,
        ),
        DashboardStat(
          title: 'Voucher Đã Đổi',
          value: '${report.totalVouchersRedeemed}',
          changePercentage: 0.0,
          icon: Icons.confirmation_number_outlined,
          color: Colors.blue,
        ),
      ];
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isOverviewLoading = false;
      notifyListeners();
    }
  }

  /// 2. Tải doanh thu 7 ngày qua (Chỉ gọi khi nhấn vào tab 7 ngày)
  Future<void> load7DaysRevenue() async {
    if (_revenue7DaysData.isNotEmpty) return; // Đã có data thì không gọi lại
    if (_isRevenue7DaysLoading) return;
    _isRevenue7DaysLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final todayStr = _getTodayStr(now);
      final sevenDaysAgo = now.subtract(const Duration(days: 6));
      final startDate7 =
          "${sevenDaysAgo.year}-${sevenDaysAgo.month.toString().padLeft(2, '0')}-${sevenDaysAgo.day.toString().padLeft(2, '0')}";

      final list = await _dashboardRepository.getRevenueReport(
        startDate: startDate7,
        endDate: todayStr,
      );
      _revenue7DaysData = List<RevenueReportEntity>.from(list);
    } catch (e) {
      debugPrint('Lỗi tải 7 ngày: $e');
    } finally {
      _isRevenue7DaysLoading = false;
      notifyListeners();
    }
  }

  /// 3. Tải doanh thu 30 ngày qua (Chỉ gọi khi nhấn vào tab 30 ngày)
  Future<void> load30DaysRevenue() async {
    if (_revenue30DaysData.isNotEmpty) return; // Đã có data thì không gọi lại
    if (_isRevenue30DaysLoading) return;
    _isRevenue30DaysLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final todayStr = _getTodayStr(now);
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));
      final startDate30 =
          "${thirtyDaysAgo.year}-${thirtyDaysAgo.month.toString().padLeft(2, '0')}-${thirtyDaysAgo.day.toString().padLeft(2, '0')}";

      final list = await _dashboardRepository.getRevenueReport(
        startDate: startDate30,
        endDate: todayStr,
      );
      _revenue30DaysData = List<RevenueReportEntity>.from(list);
    } catch (e) {
      debugPrint('Lỗi tải 30 ngày: $e');
    } finally {
      _isRevenue30DaysLoading = false;
      notifyListeners();
    }
  }

  /// 4. Tải doanh thu 12 tháng qua (Gọi API riêng /api/admin/reports/monthly-revenue)
  Future<void> load12MonthsRevenue() async {
    if (_revenue12MonthsData.isNotEmpty) return; // Đã có data thì không gọi lại
    if (_isRevenue12MonthsLoading) return;
    _isRevenue12MonthsLoading = true;
    notifyListeners();

    try {
      final list = await _dashboardRepository.getMonthlyRevenueReport();
      _revenue12MonthsData = List<RevenueReportEntity>.from(list);
    } catch (e) {
      debugPrint('Lỗi tải doanh thu 12 tháng: $e');
    } finally {
      _isRevenue12MonthsLoading = false;
      notifyListeners();
    }
  }

  /// Reset all and reload from API
  Future<void> refreshAllData() async {
    _revenue7DaysData.clear();
    _revenue30DaysData.clear();
    _revenue12MonthsData.clear();
    await loadOverviewData();
  }
}

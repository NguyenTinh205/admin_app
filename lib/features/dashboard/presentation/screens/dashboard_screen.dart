// lib/features/dashboard/presentation/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../../../core/utils/excel_helper.dart';
import '../../domain/entities/revenue_report_entity.dart';
import '../controllers/dashboard_controller.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedRevenueRange = '7days';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Đăng ký sự kiện lắng nghe chuyển đổi Tab để gọi API tương ứng (Lazy Loading)
    _tabController.addListener(_handleTabChange);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Khi vừa login vào, chỉ gọi API Overview & Doanh thu ngày hôm nay
      final controller = context.read<DashboardController>();
      controller.loadOverviewData().then((_) {
        // Tự động tải trước dữ liệu Tab đầu tiên (7 ngày qua) sau khi overview xong
        if (mounted && _tabController.index == 0) {
          controller.load7DaysRevenue();
        }
      });
    });
  }

  void _handleTabChange() {
    if (!_tabController.indexIsChanging) {
      final controller = context.read<DashboardController>();
      // Chỉ gọi API khi Overview đã hoàn tất và không còn ở trạng thái loading chính
      if (controller.isOverviewLoading) return;

      if (_tabController.index == 0) {
        if (_selectedRevenueRange == '7days') {
          controller.load7DaysRevenue();
        } else if (_selectedRevenueRange == '30days') {
          controller.load12MonthsRevenue();
        }
      }
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Consumer<DashboardController>(
        builder: (context, controller, _) {
          if (controller.isOverviewLoading) {
            return const LoadingIndicator(
              message: 'Đang tải dữ liệu thống kê...',
            );
          }

          if (controller.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: theme.colorScheme.error,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    controller.errorMessage!,
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => controller.refreshAllData(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          if (controller.stats.isEmpty) {
            return const Center(child: Text('Không có dữ liệu hiển thị.'));
          }

          return RefreshIndicator(
            onRefresh: () => controller.refreshAllData(),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tổng quan hệ thống',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Biểu đồ chi tiết về doanh số, lượng khách hàng thành viên đăng ký và hoạt động ưu đãi.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Cards Thống Kê (Responsive Grid)
                  _buildStatsGrid(context, controller.stats),
                  const SizedBox(height: 32),

                  // Tab Chọn Báo Cáo
                  Container(
                    width: 400,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicatorColor: const Color(0xFF6C63FF),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.5),
                        ),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white.withValues(alpha: 0.4),
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(text: 'Thống kê doanh thu'),
                        Tab(text: 'Thành viên mới'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Phần Biểu Đồ và Báo Cáo
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Biểu đồ chính
                      Expanded(
                        flex: context.isDesktop ? 2 : 1,
                        child: SizedBox(
                          height: 380,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildRevenueChartCard(
                                theme,
                                controller,
                                type: _selectedRevenueRange,
                              ),
                              _buildMembersChartCard(theme, controller),
                            ],
                          ),
                        ),
                      ),
                      // Hiển thị thêm hoạt động gần đây nếu là màn hình Desktop
                      if (context.isDesktop) ...[
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 1,
                          child: _buildRecentActivitiesCard(theme),
                        ),
                      ],
                    ],
                  ),

                  // Hiển thị hoạt động gần đây phía dưới nếu là Mobile/Tablet
                  if (!context.isDesktop) ...[
                    const SizedBox(height: 24),
                    _buildRecentActivitiesCard(theme),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Xây dựng lưới Responsive cho các thẻ thống kê
  Widget _buildStatsGrid(BuildContext context, List<DashboardStat> stats) {
    int crossAxisCount = 4;
    if (context.isMobile) {
      crossAxisCount = 1;
    } else if (context.isTablet) {
      crossAxisCount = 2;
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.0,
      ),
      itemBuilder: (context, index) {
        final stat = stats[index];
        return _buildStatCard(stat);
      },
    );
  }

  Widget _buildStatCard(DashboardStat stat) {
    final isPositive = stat.changePercentage >= 0;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: stat.color.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [stat.color, stat.color.withValues(alpha: 0.6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: stat.color.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(stat.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stat.title,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.55),
                      letterSpacing: 0.3,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stat.value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        isPositive
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        color: isPositive
                            ? const Color(0xFF06D6A0)
                            : const Color(0xFFEF476F),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${isPositive ? "+" : ""}${stat.changePercentage}%',
                        style: TextStyle(
                          color: isPositive
                              ? const Color(0xFF06D6A0)
                              : const Color(0xFFEF476F),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Thẻ hiển thị Biểu đồ tăng trưởng doanh thu (Line Chart)
  Widget _buildRevenueChartCard(
    ThemeData theme,
    DashboardController controller, {
    required String type,
  }) {
    final List<RevenueReportEntity> data;

    if (type == 'today') {
      data = controller.revenueTodayData;
    } else if (type == '7days') {
      data = controller.revenue7DaysData;
    } else {
      data = controller.revenue12MonthsData;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DropdownButton<String>(
                  value: type,
                  dropdownColor: const Color(0xFF1A1730),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: const [
                    DropdownMenuItem(value: 'today', child: Text('Doanh thu hôm nay')),
                    DropdownMenuItem(value: '7days', child: Text('Doanh thu 7 ngày gần đây')),
                    DropdownMenuItem(value: '30days', child: Text('Doanh thu hiển thị theo tháng')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedRevenueRange = val;
                      });
                      final ctrl = context.read<DashboardController>();
                      if (val == 'today') {
                        ctrl.loadOverviewData();
                      } else if (val == '7days') {
                        ctrl.load7DaysRevenue();
                      } else if (val == '30days') {
                        ctrl.load12MonthsRevenue();
                      }
                    }
                  },
                ),
                if (data.isNotEmpty)
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () async {
                      try {
                        final resultPath =
                            await ExcelHelper.exportRevenueReport(data);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Xuất excel thành công! Đã tải/lưu: $resultPath',
                              ),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Lỗi xuất Excel: ${e.toString()}'),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.download_rounded, size: 18),
                    label: const Text(
                      'Xuất Excel',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // Header hàng tiêu đề danh sách
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.03),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 70,
                    child: Text(
                      'Thời gian',
                      style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(
                    width: 70,
                    child: Text(
                      'Tổng đơn',
                      style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Hóa đơn (Hoàn thành / Hủy)',
                      style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(
                    width: 130,
                    child: Text(
                      'Doanh thu',
                      textAlign: TextAlign.end,
                      style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: () {
                final bool isTabLoading = type == 'today'
                    ? controller.isOverviewLoading
                    : type == '7days'
                    ? controller.isRevenue7DaysLoading
                    : controller.isRevenue12MonthsLoading;

                if (isTabLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFF6C63FF),
                      ),
                    ),
                  );
                }

                if (data.isEmpty) {
                  return Center(
                    child: Text(
                      'Không có dữ liệu doanh thu.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

                // Hàm định dạng ngày/tháng trực quan hơn
                String formatTimeLabel(String dateStr) {
                  if (dateStr.length == 10) {
                    final parts = dateStr.split('-');
                    if (parts.length == 3) return '${parts[2]}/${parts[1]}';
                  } else if (dateStr.length == 7) {
                    final parts = dateStr.split('-');
                    if (parts.length == 2) return 'Th. ${parts[1]}';
                  }
                  return dateStr;
                }

                // Hàm định dạng tiền tệ
                String formatCurrency(int value) {
                  return '${value.toString().replaceAllMapped(
                    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                    (Match m) => '${m[1]}.',
                  )} đ';
                }

                return ListView.separated(
                  itemCount: data.length,
                  separatorBuilder: (context, index) => const Divider(
                    color: Colors.white10,
                    height: 1,
                  ),
                  itemBuilder: (context, index) {
                    final item = data[index];

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          // Thời gian
                          SizedBox(
                            width: 70,
                            child: Text(
                              formatTimeLabel(item.date),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          // Tổng đơn hàng
                          SizedBox(
                            width: 70,
                            child: Text(
                              '${item.invoiceCount}',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          // Chi tiết Hóa đơn hoàn thành / Hủy
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    'Hoàn thành: ${item.completedCount}',
                                    style: const TextStyle(
                                      color: Color(0xFF06D6A0),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
                                  ),
                                  child: Text(
                                    'Hủy: ${item.cancelledCount}',
                                    style: const TextStyle(
                                      color: Color(0xFFEF476F),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Doanh thu
                          SizedBox(
                            width: 130,
                            child: Text(
                              formatCurrency(item.totalRevenue),
                              textAlign: TextAlign.end,
                              style: const TextStyle(
                                color: Color(0xFF06D6A0),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              }(),
            ),
          ],
        ),
      ),
    );
  }

  /// Thẻ hiển thị Biểu đồ thành viên đăng ký mới (Bar Chart)
  Widget _buildMembersChartCard(
    ThemeData theme,
    DashboardController controller,
  ) {
    // Lấy thông số thành viên hoạt động thực tế từ API trong controller.stats
    final activeMembersStat = controller.stats.firstWhere(
      (s) => s.title.contains('Thành viên') || s.title.contains('Members') || s.title.contains('thành viên'),
      orElse: () => DashboardStat(
        title: 'Thành Viên Hoạt Động',
        value: '0',
        changePercentage: 0.0,
        icon: Icons.people_outline,
        color: Colors.indigo,
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Thống kê thành viên sử dụng app',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.people_alt_outlined,
                      size: 36,
                      color: Color(0xFF6C63FF),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    activeMembersStat.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Thành viên hoạt động trên hệ thống',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Center(
              child: Text(
                'Dữ liệu được cập nhật tự động từ hệ thống thời gian thực.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Thẻ hoạt động gần đây
  Widget _buildRecentActivitiesCard(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hoạt động gần đây',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 48),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history_toggle_off_outlined,
                    size: 48,
                    color: const Color(0xFF6C63FF).withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Chưa có hoạt động nào được ghi nhận',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

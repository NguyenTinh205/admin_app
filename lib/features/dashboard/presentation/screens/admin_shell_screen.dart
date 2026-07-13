// lib/features/dashboard/presentation/screens/admin_shell_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/utils/responsive.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import 'dashboard_screen.dart';
import '../../../members/presentation/screens/members_screen.dart';
import '../../../staffs/presentation/screens/staffs_screen.dart';
import '../../../point_rules/presentation/screens/point_rules_screen.dart';
import '../../../rewards/presentation/screens/rewards_screen.dart';
import '../../../settings/presentation/screens/settings_screen.dart';
import '../../../invoices/presentation/screens/invoices_screen.dart';

class AdminShellScreen extends StatefulWidget {
  const AdminShellScreen({super.key});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  bool _isSidebarCollapsed = false;
  late AnimationController _animController;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const MembersScreen(),
    const InvoicesScreen(),
    const StaffsScreen(),
    const PointRulesScreen(),
    const RewardsScreen(),
    const SettingsScreen(),
  ];

  static const _menuItems = [
    _MenuItem(Icons.dashboard_rounded, Icons.dashboard_rounded, 'Thống kê'),
    _MenuItem(Icons.people_alt_rounded, Icons.people_alt_rounded, 'Thành viên'),
    _MenuItem(Icons.receipt_long_rounded, Icons.receipt_long_rounded, 'Hóa đơn'),
    _MenuItem(Icons.badge_rounded, Icons.badge_rounded, 'Nhân viên'),
    _MenuItem(Icons.stars_rounded, Icons.stars_rounded, 'Quy tắc'),
    _MenuItem(Icons.card_giftcard_rounded, Icons.card_giftcard_rounded, 'Phần thưởng'),
    _MenuItem(Icons.settings_rounded, Icons.settings_rounded, 'Cấu hình'),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();

    if (authController.isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6C63FF),
          ),
        ),
      );
    }

    if (!authController.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      });
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF6C63FF),
          ),
        ),
      );
    }

    final String adminName = authController.currentUser?.name ?? 'Quản trị viên';
    final String adminRole = authController.currentUser?.role ?? 'ADMIN';
    final bool isAdmin = adminRole == 'ADMIN' || adminRole == 'SUPER_ADMIN';

    return Scaffold(
      backgroundColor: const Color(0xFF0F0C29),
      appBar: context.isMobile
          ? AppBar(
              title: const Text('Admin Dashboard',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              backgroundColor: const Color(0xFF1A1730),
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _buildAvatarBadge(adminName),
                ),
              ],
            )
          : null,
      drawer: context.isMobile
          ? Drawer(
              backgroundColor: const Color(0xFF0F0C29),
              child: _buildSidebar(showText: true, name: adminName, role: adminRole),
            )
          : null,
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
              ),
            ),
          ),
          SafeArea(
            child: Row(
              children: [
                if (!context.isMobile)
                  _buildSidebar(
                    showText: !_isSidebarCollapsed,
                    name: adminName,
                    role: adminRole,
                  ),
                Expanded(
                  child: Column(
                    children: [
                      if (!context.isMobile)
                        _buildTopbar(adminName, adminRole),
                      Expanded(
                        child: isAdmin
                            ? _screens[_selectedIndex]
                            : _buildAccessDeniedScreen(authController),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar({
    required bool showText,
    required String name,
    required String role,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      width: showText ? 240 : 72,
      decoration: BoxDecoration(
        color: const Color(0x08FFFFFF),
        border: Border(
          right: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Column(
        children: [
          // Logo
          Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Row(
              mainAxisAlignment: showText
                  ? MainAxisAlignment.spaceBetween
                  : MainAxisAlignment.center,
              children: [
                if (showText)
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF48CAE4)],
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.dashboard_rounded,
                            color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'ADMIN PRO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  )
                else
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF48CAE4)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.dashboard_rounded,
                        color: Colors.white, size: 18),
                  ),
                if (showText)
                  IconButton(
                    icon: Icon(Icons.chevron_left,
                        color: Colors.white.withValues(alpha: 0.4), size: 20),
                    onPressed: () => setState(() => _isSidebarCollapsed = true),
                    tooltip: 'Thu gọn menu',
                  ),
              ],
            ),
          ),

          // Menu items
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                children: [
                  if (!showText)
                    IconButton(
                      icon: Icon(Icons.chevron_right,
                          color: Colors.white.withValues(alpha: 0.4), size: 20),
                      onPressed: () => setState(() => _isSidebarCollapsed = false),
                      tooltip: 'Mở rộng menu',
                    ),
                  if (!showText) const SizedBox(height: 8),
                  ..._menuItems.asMap().entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: _buildMenuItem(
                        item: entry.value,
                        index: entry.key,
                        showText: showText,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),

          // User info & Logout
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
              ),
            ),
            child: Column(
              children: [
                if (showText)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                    child: Row(
                      children: [
                        _buildAvatarBadge(name),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                role,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                  child: _buildLogoutButton(showText),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required _MenuItem item,
    required int index,
    required bool showText,
  }) {
    final bool isSelected = _selectedIndex == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [
                  const Color(0xFF6C63FF).withValues(alpha: 0.25),
                  const Color(0xFF48CAE4).withValues(alpha: 0.08),
                ],
              )
            : null,
        borderRadius: BorderRadius.circular(12),
        border: isSelected
            ? Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.4))
            : Border.all(color: Colors.transparent),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            setState(() => _selectedIndex = index);
            if (context.isMobile) Navigator.pop(context);
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: 12,
              horizontal: showText ? 14 : 0,
            ),
            child: Row(
              mainAxisAlignment:
                  showText ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: isSelected
                      ? (bounds) => const LinearGradient(
                            colors: [Color(0xFF6C63FF), Color(0xFF48CAE4)],
                          ).createShader(bounds)
                      : (bounds) => LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0.4),
                              Colors.white.withValues(alpha: 0.4),
                            ],
                          ).createShader(bounds),
                  child: Icon(
                    isSelected ? item.activeIcon : item.icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                if (showText) ...[
                  const SizedBox(width: 12),
                  Text(
                    item.title,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : Colors.white.withValues(alpha: 0.5),
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(bool showText) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showLogoutDialog(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 10,
            horizontal: showText ? 14 : 0,
          ),
          child: Row(
            mainAxisAlignment:
                showText ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(Icons.logout_rounded,
                  color: const Color(0xFFEF476F).withValues(alpha: 0.8), size: 20),
              if (showText) ...[
                const SizedBox(width: 12),
                Text(
                  'Đăng xuất',
                  style: TextStyle(
                    color: const Color(0xFFEF476F).withValues(alpha: 0.8),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarBadge(String name) {
    final initials =
        name.isNotEmpty ? name.trim().split(' ').map((w) => w[0]).take(2).join() : 'A';
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6C63FF), Color(0xFF48CAE4)],
        ),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTopbar(String name, String role) {
    final titles = [
      'Tổng quan hệ thống',
      'Quản lý thành viên',
      'Quản lý hóa đơn',
      'Quản lý nhân viên',
      'Quy tắc tích điểm',
      'Phần thưởng & ưu đãi',
      'Cấu hình hệ thống',
    ];

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Breadcrumb title
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF6C63FF), Color(0xFF48CAE4)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                titles[_selectedIndex],
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),

          // Right section
          Row(
            children: [
              // Notification button
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: IconButton(
                  icon: Icon(Icons.notifications_none_rounded,
                      size: 18, color: Colors.white.withValues(alpha: 0.6)),
                  onPressed: () {},
                  padding: EdgeInsets.zero,
                ),
              ),
              const SizedBox(width: 12),

              // Divider
              Container(
                width: 1,
                height: 28,
                color: Colors.white.withValues(alpha: 0.1),
              ),
              const SizedBox(width: 12),

              // User info
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    role,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              _buildAvatarBadge(name),
            ],
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi hệ thống?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthController>().logout();
            },
            child: const Text('Đăng xuất',
                style: TextStyle(color: Color(0xFFEF476F))),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessDeniedScreen(AuthController authController) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(40),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFEF476F).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.gpp_bad_outlined,
                  color: Color(0xFFEF476F), size: 40),
            ),
            const SizedBox(height: 24),
            const Text(
              'Không có quyền truy cập',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tài khoản của bạn không được phân quyền truy cập các tính năng quản trị.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.5),
                fontSize: 14,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: () => authController.logout(),
              icon: const Icon(Icons.logout_rounded, size: 18),
              label: const Text('Đăng xuất'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final IconData activeIcon;
  final String title;

  const _MenuItem(this.icon, this.activeIcon, this.title);
}

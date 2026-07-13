// lib/features/settings/presentation/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/settings_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settingsController = context.watch<SettingsController>();

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cấu hình hệ thống',
              style: theme.textTheme.titleLarge?.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 8),
            Text(
              'Tùy chỉnh giao diện, ngôn ngữ hiển thị và cấu hình máy chủ.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),

            // Card Cài đặt Giao Diện
            _buildSettingsSection(
              theme,
              title: 'Giao Diện & Hiển Thị',
              children: [
                SwitchListTile(
                  title: const Text('Chế độ tối (Dark Mode)'),
                  subtitle: const Text('Chuyển đổi giao diện sang màu Slate dịu mắt hơn.'),
                  value: settingsController.isDarkMode,
                  secondary: const Icon(Icons.dark_mode_outlined),
                  onChanged: (val) {
                    context.read<SettingsController>().toggleThemeMode(val);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Ngôn ngữ hệ thống'),
                  subtitle: const Text('Ngôn ngữ hiển thị trên bảng điều khiển.'),
                  trailing: DropdownButton<String>(
                    value: settingsController.language,
                    underline: const SizedBox(),
                    items: const [
                      DropdownMenuItem(value: 'vi', child: Text('Tiếng Việt')),
                      DropdownMenuItem(value: 'en', child: Text('English')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        context.read<SettingsController>().setLanguage(val);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Card Cài đặt Thông Báo
            _buildSettingsSection(
              theme,
              title: 'Cấu Hình Thông Báo',
              children: [
                SwitchListTile(
                  title: const Text('Thông báo qua Email'),
                  subtitle: const Text('Gửi báo cáo doanh thu hàng ngày về email quản trị viên.'),
                  value: settingsController.emailNotifications,
                  secondary: const Icon(Icons.email_outlined),
                  onChanged: (val) {
                    context.read<SettingsController>().toggleEmailNotifications(val);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.security_outlined),
                  title: const Text('Cảnh báo bảo mật nâng cao'),
                  subtitle: const Text('Thông báo ngay lập tức khi phát hiện đăng nhập lạ.'),
                  trailing: Switch(
                    value: true,
                    onChanged: (val) {},
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Card Thông Tin Phiên Bản
            _buildSettingsSection(
              theme,
              title: 'Thông Tin Hệ Thống',
              children: const [
                ListTile(
                  leading: Icon(Icons.info_outline),
                  title: Text('Phiên bản phần mềm'),
                  trailing: Text('v0.1.0-alpha', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.cloud_done_outlined),
                  title: Text('Trạng thái kết nối máy chủ'),
                  trailing: Text('Ổn định (Ping: 24ms)', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Hàm xây dựng tiêu đề phân mục cấu hình
  Widget _buildSettingsSection(
    ThemeData theme, {
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16.0, bottom: 16.0, top: 8.0),
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ...children,
          ],
        ),
      ),
    );
  }
}

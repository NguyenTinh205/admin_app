// lib/features/users/presentation/screens/users_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/user_manage_entity.dart';
import '../controllers/users_controller.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsersController>().loadUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Consumer<UsersController>(
        builder: (context, controller, _) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header điều khiển
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quản lý thành viên',
                          style: theme.textTheme.titleLarge?.copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Thêm mới, chỉnh sửa thông tin và phân quyền người dùng hệ thống.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showAddEditUserDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Thêm thành viên'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Bộ lọc & Tìm kiếm
                _buildFilterBar(context, controller),
                const SizedBox(height: 16),

                // Danh sách / Bảng dữ liệu
                Expanded(
                  child: controller.isLoading
                      ? const LoadingIndicator(message: 'Đang tải danh sách thành viên...')
                      : controller.filteredUsers.isEmpty
                          ? const Center(child: Text('Không tìm thấy thành viên nào.'))
                          : Responsive(
                              mobile: _buildListView(context, controller.filteredUsers),
                              desktop: _buildTableView(context, controller.filteredUsers),
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Xây dựng thanh công cụ tìm kiếm và lọc
  Widget _buildFilterBar(BuildContext context, UsersController controller) {
    return Row(
      children: [
        // Thanh tìm kiếm
        Expanded(
          flex: 2,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo tên hoặc email...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: controller.searchUsers,
          ),
        ),
        const SizedBox(width: 16),
        // Bộ lọc vai trò
        Expanded(
          flex: 1,
          child: DropdownButtonFormField<String>(
            initialValue: controller.roleFilter,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            items: const [
              DropdownMenuItem(value: 'ALL', child: Text('Tất cả vai trò')),
              DropdownMenuItem(value: 'ADMIN', child: Text('Admin')),
              DropdownMenuItem(value: 'STAFF', child: Text('Staff')),
              DropdownMenuItem(value: 'USER', child: Text('User')),
            ],
            onChanged: (val) {
              if (val != null) controller.filterByRole(val);
            },
          ),
        ),
      ],
    );
  }

  /// Bố cục dạng Bảng (DataTable) tối ưu cho màn hình Desktop
  Widget _buildTableView(BuildContext context, List<UserManageEntity> users) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(theme.primaryColor.withOpacity(0.05)),
            columns: const [
              DataColumn(label: Text('Tên thành viên', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Vai trò', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Ngày tham gia', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Hành động', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: users.map((user) {
              return DataRow(
                cells: [
                  DataCell(Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(user.email)),
                  DataCell(_buildRoleChip(user.role)),
                  DataCell(_buildStatusChip(user.isActive)),
                  DataCell(Text(user.createdAt)),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                          onPressed: () => _showAddEditUserDialog(context, user: user),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                          onPressed: () => _showDeleteConfirmDialog(context, user.id, user.name),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  /// Bố cục dạng Danh sách (Card List) tối ưu cho màn hình Mobile
  Widget _buildListView(BuildContext context, List<UserManageEntity> users) {
    return ListView.builder(
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
                _buildRoleChip(user.role),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Email: ${user.email}'),
                const SizedBox(height: 4),
                Text('Ngày tạo: ${user.createdAt}'),
                const SizedBox(height: 8),
                _buildStatusChip(user.isActive),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                  onPressed: () => _showAddEditUserDialog(context, user: user),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () => _showDeleteConfirmDialog(context, user.id, user.name),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Nhãn hiển thị Phân quyền
  Widget _buildRoleChip(String role) {
    Color color;
    switch (role) {
      case 'ADMIN':
        color = Colors.red;
        break;
      case 'STAFF':
        color = Colors.blue;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        role,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// Nhãn hiển thị Trạng thái hoạt động
  Widget _buildStatusChip(bool isActive) {
    final color = isActive ? Colors.green : Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  /// Dialog thêm / sửa người dùng
  void _showAddEditUserDialog(BuildContext context, {UserManageEntity? user}) {
    final isEdit = user != null;
    final nameController = TextEditingController(text: user?.name ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    String selectedRole = user?.role ?? 'USER';
    bool isActive = user?.isActive ?? true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Chỉnh sửa thành viên' : 'Thêm thành viên mới'),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 400,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(controller: nameController, labelText: 'Tên hiển thị'),
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: emailController,
                        labelText: 'Địa chỉ Email',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedRole,
                        decoration: const InputDecoration(
                          labelText: 'Phân quyền',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'ADMIN', child: Text('Admin')),
                          DropdownMenuItem(value: 'STAFF', child: Text('Staff')),
                          DropdownMenuItem(value: 'USER', child: Text('User')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() => selectedRole = val);
                          }
                        },
                      ),
                      if (isEdit) ...[
                        const SizedBox(height: 16),
                        SwitchListTile(
                          title: const Text('Trạng thái hoạt động'),
                          value: isActive,
                          onChanged: (val) {
                            setDialogState(() => isActive = val);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy'),
                ),
                TextButton(
                  onPressed: () {
                    final usersController = context.read<UsersController>();
                    if (isEdit) {
                      usersController.updateUser(
                        user.id,
                        name: nameController.text,
                        email: emailController.text,
                        role: selectedRole,
                        isActive: isActive,
                      );
                    } else {
                      usersController.createUser(
                        nameController.text,
                        emailController.text,
                        selectedRole,
                      );
                    }
                    Navigator.pop(context);
                  },
                  child: Text(isEdit ? 'Cập nhật' : 'Thêm mới'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  /// Dialog xác nhận xóa người dùng
  void _showDeleteConfirmDialog(BuildContext context, String id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc chắn muốn xóa thành viên "$name" khỏi hệ thống không? Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () {
              context.read<UsersController>().deleteUser(id);
              Navigator.pop(context);
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

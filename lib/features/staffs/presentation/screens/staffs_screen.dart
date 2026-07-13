// lib/features/staffs/presentation/screens/staffs_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/staff_entity.dart';
import '../controllers/staffs_controller.dart';

class StaffsScreen extends StatefulWidget {
  const StaffsScreen({super.key});

  @override
  State<StaffsScreen> createState() => _StaffsScreenState();
}

class _StaffsScreenState extends State<StaffsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffsController>().loadStaffs();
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
      body: Consumer<StaffsController>(
        builder: (context, controller, _) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quản lý nhân viên',
                            style: theme.textTheme.titleLarge?.copyWith(fontSize: 26),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Phân công vai trò, quản lý tài khoản và giám sát trạng thái làm việc của nhân viên.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    ElevatedButton.icon(
                      onPressed: () => _showAddEditStaffDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Thêm nhân viên'),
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

                _buildFilterBar(controller),
                const SizedBox(height: 16),

                Expanded(
                  child: controller.isLoading
                      ? const LoadingIndicator(message: 'Đang tải danh sách nhân viên...')
                      : controller.filteredStaffs.isEmpty
                          ? const Center(child: Text('Không tìm thấy nhân viên nào.'))
                          : Responsive(
                              mobile: _buildListView(context, controller.filteredStaffs),
                              desktop: _buildTableView(context, controller.filteredStaffs),
                            ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterBar(StaffsController controller) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo tên, số điện thoại, email...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: controller.searchStaffs,
          ),
        ),
        const SizedBox(width: 16),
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
              DropdownMenuItem(value: 'ADMIN', child: Text('ADMIN')),
              DropdownMenuItem(value: 'MANAGER', child: Text('MANAGER')),
              DropdownMenuItem(value: 'STAFF', child: Text('STAFF')),
            ],
            onChanged: (val) {
              if (val != null) controller.filterByRole(val);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTableView(BuildContext context, List<StaffEntity> staffs) {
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
              DataColumn(label: Text('Tên nhân viên', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Vai trò', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Mã nhân viên', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Ngày tham gia', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Hành động', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: staffs.map((staff) {
              return DataRow(
                cells: [
                  DataCell(Text(staff.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(_buildRoleChip(staff.role)),
                  DataCell(Text(staff.phone)),
                  DataCell(Text(staff.email)),
                  DataCell(_buildStatusChip(staff.status)),
                  DataCell(Text(staff.joinedDate)),
                DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Nút Mở vô hiệu hóa - nổi bật khi bị BLOCKED
                        if (staff.status == 'BLOCKED')
                          Padding(
                            padding: const EdgeInsets.only(right: 4),
                            child: Tooltip(
                              message: 'Mở vô hiệu hóa',
                              child: InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => context.read<StaffsController>().toggleStaffStatus(staff.id),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF06D6A0), Color(0xFF048A81)],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(0xFF06D6A0).withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.lock_open_rounded, color: Colors.white, size: 14),
                                      SizedBox(width: 4),
                                      Text(
                                        'Mở khóa',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.lock_outline_rounded, color: Colors.orange),
                            tooltip: 'Khóa tài khoản',
                            iconSize: 20,
                            onPressed: () => context.read<StaffsController>().toggleStaffStatus(staff.id),
                          ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                          iconSize: 20,
                          onPressed: () => _showAddEditStaffDialog(context, staff: staff),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                          iconSize: 20,
                          onPressed: () => _showDeleteConfirmDialog(context, staff),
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

  Widget _buildListView(BuildContext context, List<StaffEntity> staffs) {
    return ListView.builder(
      itemCount: staffs.length,
      itemBuilder: (context, index) {
        final staff = staffs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: staff.status == 'BLOCKED'
                ? BorderSide(color: const Color(0xFFEF476F).withValues(alpha: 0.3))
                : BorderSide.none,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        staff.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                    _buildRoleChip(staff.role),
                  ],
                ),
                const SizedBox(height: 8),
                Text('Mã NV: ${staff.phone}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                Text('Email: ${staff.email}',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        _buildStatusChip(staff.status),
                        const SizedBox(width: 8),
                        Text(
                          'Vào làm: ${staff.joinedDate}',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.4)),
                        ),
                      ],
                    ),
                    // Action buttons
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (staff.status == 'BLOCKED') ...
                          [
                            // Nút Mở vô hiệu hóa nổi bật
                            InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => context.read<StaffsController>().toggleStaffStatus(staff.id),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [Color(0xFF06D6A0), Color(0xFF048A81)],
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF06D6A0).withValues(alpha: 0.35),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.lock_open_rounded,
                                        color: Colors.white, size: 14),
                                    SizedBox(width: 4),
                                    Text(
                                      'Mở khóa',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert_rounded, size: 20),
                          onSelected: (val) {
                            if (val == 'toggle_status') {
                              context.read<StaffsController>().toggleStaffStatus(staff.id);
                            } else if (val == 'edit') {
                              _showAddEditStaffDialog(context, staff: staff);
                            } else if (val == 'delete') {
                              _showDeleteConfirmDialog(context, staff);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'toggle_status',
                              child: Row(
                                children: [
                                  Icon(
                                    staff.status == 'BLOCKED'
                                        ? Icons.lock_open_rounded
                                        : Icons.lock_outline_rounded,
                                    size: 18,
                                    color: staff.status == 'BLOCKED'
                                        ? const Color(0xFF06D6A0)
                                        : Colors.orange,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(staff.status == 'BLOCKED'
                                      ? 'Mở khóa tài khoản'
                                      : 'Khóa tài khoản'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 18, color: Colors.blue),
                                  SizedBox(width: 8),
                                  Text('Chỉnh sửa'),
                                ],
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  Icon(Icons.delete_outline_rounded,
                                      size: 18, color: Colors.redAccent),
                                  SizedBox(width: 8),
                                  Text('Xóa nhân viên',
                                      style: TextStyle(color: Colors.redAccent)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRoleChip(String role) {
    Color color;
    String text;
    switch (role) {
      case 'ADMIN':
        color = Colors.purple;
        text = 'ADMIN';
        break;
      case 'MANAGER':
        color = Colors.blue;
        text = 'MANAGER';
        break;
      case 'STAFF':
      case 'SUPPORT':
      default:
        color = Colors.grey;
        text = 'STAFF';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String text;
    switch (status) {
      case 'ACTIVE':
        color = Colors.green;
        text = 'Hoạt động';
        break;
      case 'LEAVE':
        color = Colors.orange;
        text = 'Nghỉ phép';
        break;
      default:
        color = Colors.red;
        text = 'Đã khóa';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showAddEditStaffDialog(BuildContext context, {StaffEntity? staff}) {
    final staffsController = context.read<StaffsController>();
    final isEdit = staff != null;
    final nameController = TextEditingController(text: staff?.name ?? '');
    final emailController = TextEditingController(text: staff?.email ?? '');
    final phoneController = TextEditingController(
      text: staff?.phone ?? staffsController.generateNextEmployeeCode(),
    );
    String selectedRole = staff?.role ?? 'STAFF';
    if (selectedRole == 'SUPPORT' || selectedRole == 'CASHIER' || selectedRole == 'WIDGET_MANAGER') {
      selectedRole = 'STAFF';
    }
    String selectedStatus = staff?.status ?? 'ACTIVE';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEdit ? 'Chỉnh sửa nhân viên' : 'Thêm nhân viên mới'),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(controller: nameController, labelText: 'Tên nhân viên'),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: phoneController,
                      labelText: 'Mã nhân viên',
                      enabled: false, // Tự động tăng, không cho phép chỉnh sửa
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(controller: emailController, labelText: 'Email', keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      decoration: const InputDecoration(labelText: 'Vai trò', border: OutlineInputBorder()),
                      items: const [
                        DropdownMenuItem(value: 'ADMIN', child: Text('ADMIN')),
                        DropdownMenuItem(value: 'MANAGER', child: Text('MANAGER')),
                        DropdownMenuItem(value: 'STAFF', child: Text('STAFF')),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => selectedRole = val);
                      },
                    ),
                    if (isEdit) ...[
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(labelText: 'Trạng thái hoạt động', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'ACTIVE', child: Text('Đang hoạt động')),
                          DropdownMenuItem(value: 'LEAVE', child: Text('Nghỉ phép')),
                          DropdownMenuItem(value: 'BLOCKED', child: Text('Khóa tài khoản')),
                        ],
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedStatus = val);
                        },
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                TextButton(
                  onPressed: () {
                    final staffsController = context.read<StaffsController>();
                    if (isEdit) {
                      staffsController.updateStaff(
                        staff.id,
                        name: nameController.text,
                        phone: phoneController.text,
                        email: emailController.text,
                        role: selectedRole,
                        status: selectedStatus,
                      ).then((success) {
                        if (success) {
                          if (context.mounted) Navigator.pop(context);
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(staffsController.errorMessage ?? 'Không thể cập nhật tài khoản nhân viên.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      });
                    } else {
                      staffsController.createStaff(
                        nameController.text,
                        emailController.text,
                        phoneController.text,
                        selectedRole,
                      ).then((success) {
                        if (success) {
                          if (context.mounted) Navigator.pop(context);
                        } else {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(staffsController.errorMessage ?? 'Không thể tạo tài khoản nhân viên mới.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      });
                    }
                  },
                  child: Text(isEdit ? 'Lưu' : 'Thêm'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, StaffEntity staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa nhân viên'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bạn có chắc chắn muốn xóa nhân viên sau không?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_rounded, color: Colors.redAccent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(staff.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(staff.email,
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withValues(alpha: 0.5))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Hành động này không thể hoàn tác.',
              style: TextStyle(color: Colors.red.withValues(alpha: 0.8), fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              Navigator.pop(context);
              final controller = context.read<StaffsController>();
              final success = await controller.deleteStaff(staff.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Đã xóa nhân viên "${staff.name}" thành công!'
                        : (controller.errorMessage ?? 'Xóa nhân viên thất bại!')),
                    backgroundColor: success ? const Color(0xFF06D6A0) : Colors.redAccent,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            icon: const Icon(Icons.delete_rounded, size: 18),
            label: const Text('Xóa nhân viên'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }
}

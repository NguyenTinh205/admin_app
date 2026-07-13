// lib/features/members/presentation/screens/members_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/member_entity.dart';
import '../controllers/members_controller.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MembersController>().loadMembers();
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
      body: Consumer<MembersController>(
        builder: (context, controller, _) {
          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quản lý thành viên (Khách hàng)',
                          style: theme.textTheme.titleLarge?.copyWith(fontSize: 26),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Quản lý thông tin khách hàng, tích lũy điểm thưởng và lịch sử ưu đãi.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Lọc & Tìm kiếm
                _buildFilterBar(controller),
                const SizedBox(height: 16),

                // Nội dung
                Expanded(
                  child: controller.isLoading
                      ? const LoadingIndicator(message: 'Đang tải danh sách thành viên...')
                      : controller.errorMessage != null
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.error_outline, color: theme.colorScheme.error, size: 48),
                                  const SizedBox(height: 16),
                                  Text(
                                    controller.errorMessage!,
                                    style: TextStyle(color: theme.colorScheme.error, fontSize: 16),
                                  ),
                                  const SizedBox(height: 16),
                                  ElevatedButton.icon(
                                    onPressed: controller.loadMembers,
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Thử lại'),
                                  ),
                                ],
                              ),
                            )
                          : controller.filteredMembers.isEmpty
                              ? const Center(child: Text('Không tìm thấy thành viên nào.'))
                              : Responsive(
                                  mobile: _buildListView(context, controller.filteredMembers),
                                  desktop: _buildTableView(context, controller.filteredMembers),
                                ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterBar(MembersController controller) {
    final isMobile = MediaQuery.of(context).size.width < 1100;
    if (isMobile) {
      return Column(
        children: [
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm theo tên, số điện thoại, email...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: controller.searchMembers,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: controller.levelFilter,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('Tất cả hạng')),
                    DropdownMenuItem(value: 'Đồng', child: Text('Hạng Đồng')),
                    DropdownMenuItem(value: 'Bạc', child: Text('Hạng Bạc')),
                    DropdownMenuItem(value: 'Vàng', child: Text('Hạng Vàng')),
                    DropdownMenuItem(value: 'Bạch Kim', child: Text('Hạng Bạch Kim')),
                    DropdownMenuItem(value: 'Kim Cương', child: Text('Hạng Kim Cương')),
                  ],
                  onChanged: (val) {
                    if (val != null) controller.filterByLevel(val);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: controller.statusFilter,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'ALL', child: Text('Tất cả trạng thái')),
                    DropdownMenuItem(value: 'ACTIVE', child: Text('Đang hoạt động')),
                    DropdownMenuItem(value: 'INACTIVE', child: Text('Vô hiệu hóa')),
                  ],
                  onChanged: (val) {
                    if (val != null) controller.filterByStatus(val);
                  },
                ),
              ),
            ],
          ),
        ],
      );
    }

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
            onChanged: controller.searchMembers,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: DropdownButtonFormField<String>(
            value: controller.levelFilter,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            items: const [
              DropdownMenuItem(value: 'ALL', child: Text('Tất cả hạng')),
              DropdownMenuItem(value: 'Đồng', child: Text('Hạng Đồng')),
              DropdownMenuItem(value: 'Bạc', child: Text('Hạng Bạc')),
              DropdownMenuItem(value: 'Vàng', child: Text('Hạng Vàng')),
              DropdownMenuItem(value: 'Bạch Kim', child: Text('Hạng Bạch Kim')),
              DropdownMenuItem(value: 'Kim Cương', child: Text('Hạng Kim Cương')),
            ],
            onChanged: (val) {
              if (val != null) controller.filterByLevel(val);
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 1,
          child: DropdownButtonFormField<String>(
            value: controller.statusFilter,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            items: const [
              DropdownMenuItem(value: 'ALL', child: Text('Tất cả trạng thái')),
              DropdownMenuItem(value: 'ACTIVE', child: Text('Đang hoạt động')),
              DropdownMenuItem(value: 'INACTIVE', child: Text('Vô hiệu hóa')),
            ],
            onChanged: (val) {
              if (val != null) controller.filterByStatus(val);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTableView(BuildContext context, List<MemberEntity> members) {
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
              DataColumn(label: Text('Số điện thoại', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Hạng', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Thao tác', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: members.map((member) {
              return DataRow(
                cells: [
                  DataCell(Text(member.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                  DataCell(Text(member.phone)),
                  DataCell(Text(member.email.isNotEmpty ? member.email : '-')),
                  DataCell(_buildLevelChip(member.memberLevel)),
                  DataCell(_buildStatusChip(member.isActive)),
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                          tooltip: 'Cộng/Trừ điểm',
                          onPressed: () => _showAdjustPointsDialog(context, member),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                          onPressed: () => _showEditMemberDialog(context, member),
                        ),
                        if (member.isActive)
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                            tooltip: 'Vô hiệu hóa',
                            onPressed: () => _showDeleteConfirmDialog(context, member),
                          )
                        else
                          IconButton(
                            icon: const Icon(Icons.play_circle_outline, color: Colors.green),
                            tooltip: 'Kích hoạt lại',
                            onPressed: () => _showReactivateConfirmDialog(context, member),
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

  Widget _buildListView(BuildContext context, List<MemberEntity> members) {
    return ListView.builder(
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            title: Row(
              children: [
                Expanded(child: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                _buildLevelChip(member.memberLevel),
                const SizedBox(width: 8),
                _buildStatusChip(member.isActive),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('SĐT: ${member.phone}'),
                Text('Email: ${member.email}'),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Điểm: ${member.totalPoints} pts', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
                    Row(
                      children: [
                        TextButton.icon(
                          onPressed: () => _showPointHistoryDialog(context, member),
                          icon: const Icon(Icons.history, size: 16),
                          label: const Text('Lịch sử'),
                        ),
                        TextButton.icon(
                          onPressed: () => _showAdjustPointsDialog(context, member),
                          icon: const Icon(Icons.add_circle_outline, size: 16, color: Colors.green),
                          label: const Text('Điểm', style: TextStyle(color: Colors.green)),
                        ),
                      ],
                    )
                  ],
                ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'edit') {
                  _showEditMemberDialog(context, member);
                } else if (val == 'delete') {
                  _showDeleteConfirmDialog(context, member);
                } else if (val == 'activate') {
                  _showReactivateConfirmDialog(context, member);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Chỉnh sửa')),
                PopupMenuItem(
                  value: member.isActive ? 'delete' : 'activate',
                  child: Text(
                    member.isActive ? 'Vô hiệu hóa' : 'Kích hoạt lại',
                    style: TextStyle(color: member.isActive ? Colors.red : Colors.green),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLevelChip(String level) {
    Color color;
    switch (level) {
      case 'Kim Cương':
        color = Colors.purple;
        break;
      case 'Bạch Kim':
        color = Colors.teal;
        break;
      case 'Vàng':
        color = Colors.amber.shade800;
        break;
      case 'Bạc':
        color = Colors.blueGrey;
        break;
      case 'Đồng':
        color = Colors.brown;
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
        level,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildStatusChip(bool isActive) {
    final color = isActive ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isActive ? 'Đang hoạt động' : 'Vô hiệu hóa',
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _showEditMemberDialog(BuildContext context, MemberEntity member) {
    final nameController = TextEditingController(text: member.name);
    final emailController = TextEditingController(text: member.email);
    final phoneController = TextEditingController(text: member.phone);
    bool isActive = member.isActive;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Chỉnh sửa thông tin thành viên'),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomTextField(controller: nameController, labelText: 'Tên thành viên'),
                    const SizedBox(height: 16),
                    CustomTextField(controller: phoneController, labelText: 'Số điện thoại', keyboardType: TextInputType.phone),
                    const SizedBox(height: 16),
                    CustomTextField(controller: emailController, labelText: 'Email', keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Trạng thái hoạt động'),
                      value: isActive,
                      onChanged: (val) => setDialogState(() => isActive = val),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                TextButton(
                  onPressed: () {
                    final membersController = context.read<MembersController>();
                    membersController.updateMember(
                      member.id,
                      name: nameController.text,
                      phone: phoneController.text,
                      email: emailController.text,
                      isActive: isActive,
                    ).then((success) {
                      if (success) {
                        if (context.mounted) Navigator.pop(context);
                      } else {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(membersController.errorMessage ?? 'Không thể cập nhật thành viên.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    });
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAdjustPointsDialog(BuildContext context, MemberEntity member) {
    final amountController = TextEditingController();
    final descController = TextEditingController(text: 'Điều chỉnh điểm thủ công');
    bool isAddition = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Điều chỉnh điểm: ${member.name}'),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ChoiceChip(
                          label: const Text('Cộng điểm (+)'),
                          selected: isAddition,
                          selectedColor: Colors.green.shade100,
                          onSelected: (selected) => setDialogState(() => isAddition = true),
                        ),
                        const SizedBox(width: 16),
                        ChoiceChip(
                          label: const Text('Trừ điểm (-)'),
                          selected: !isAddition,
                          selectedColor: Colors.red.shade100,
                          onSelected: (selected) => setDialogState(() => isAddition = false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: amountController,
                      labelText: 'Số điểm',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      controller: descController,
                      labelText: 'Lý do/Nội dung điều chỉnh',
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
                TextButton(
                  onPressed: () {
                    final points = int.tryParse(amountController.text) ?? 0;
                    if (points > 0) {
                      final adjustedAmount = isAddition ? points : -points;
                      context.read<MembersController>().adjustPoints(
                            member.id,
                            adjustedAmount,
                            descController.text,
                          );
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Xác nhận'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPointHistoryDialog(BuildContext context, MemberEntity member) async {
    // Hiển thị vòng xoay loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Tải chi tiết khách hàng bao gồm hóa đơn từ API
    final detailedMember = await context.read<MembersController>().loadCustomerDetail(member.id);

    // Tắt vòng xoay loading
    if (context.mounted) Navigator.pop(context);

    if (detailedMember == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể tải chi tiết hóa đơn khách hàng.')),
        );
      }
      return;
    }

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Lịch sử mua hàng & Hóa đơn: ${detailedMember.name}'),
          content: SizedBox(
            width: 600,
            height: 450,
            child: detailedMember.invoices.isEmpty
                ? const Center(child: Text('Không có lịch sử hóa đơn nào.'))
                : ListView.separated(
                    itemCount: detailedMember.invoices.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final invoice = detailedMember.invoices[index];
                      final formattedAmount = invoice.finalAmount.toString().replaceAllMapped(
                            RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                            (Match m) => '${m[1]}.',
                          );
                      return ListTile(
                        leading: const Icon(Icons.receipt_long, color: Colors.blue),
                        title: Text(
                          'Mã HĐ: ${invoice.invoiceCode}',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(height: 4),
                            Text('Chi nhánh: ${invoice.branchName}', style: const TextStyle(fontSize: 12)),
                            Text(
                              'Ngày: ${invoice.paidAt.isNotEmpty ? invoice.paidAt : invoice.createdAt}',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '$formattedAmount đ',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 14),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: (invoice.status.toUpperCase() == 'PAID' || invoice.status.toUpperCase() == 'COMPLETED' ? Colors.green : Colors.orange).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                (invoice.status.toUpperCase() == 'PAID' || invoice.status.toUpperCase() == 'COMPLETED') ? 'Đã thanh toán' : 'Chờ thanh toán',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: (invoice.status.toUpperCase() == 'PAID' || invoice.status.toUpperCase() == 'COMPLETED') ? Colors.green : Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Đóng')),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, MemberEntity member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận vô hiệu hóa'),
        content: Text('Bạn có chắc chắn muốn vô hiệu hóa hoạt động của thành viên "${member.name}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              final controller = context.read<MembersController>();
              controller.deleteMember(member.id).then((success) {
                if (success) {
                  if (context.mounted) Navigator.pop(context);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(controller.errorMessage ?? 'Không thể vô hiệu hóa khách hàng.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              });
            },
            child: const Text('Vô hiệu hóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showReactivateConfirmDialog(BuildContext context, MemberEntity member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận kích hoạt lại'),
        content: Text('Bạn có chắc chắn muốn kích hoạt lại tài khoản của thành viên "${member.name}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () {
              final controller = context.read<MembersController>();
              controller.updateMember(
                member.id,
                isActive: true,
              ).then((success) {
                if (success) {
                  if (context.mounted) Navigator.pop(context);
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(controller.errorMessage ?? 'Không thể kích hoạt lại khách hàng.'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              });
            },
            child: const Text('Kích hoạt', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }
}

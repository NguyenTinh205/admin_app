// lib/features/rewards/presentation/screens/rewards_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/reward_entity.dart';
import '../controllers/rewards_controller.dart';
import '../../../point_rules/presentation/controllers/point_rules_controller.dart';
import '../../../point_rules/domain/entities/tier_entity.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RewardsController>().loadRewards();
      context.read<PointRulesController>().loadRules();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Consumer<RewardsController>(
          builder: (context, controller, _) {
            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Quản lý phần thưởng & ưu đãi',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Thiết lập quà tặng, voucher giảm giá và số điểm tích lũy cần thiết.',
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 13),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          _showAddVoucherDialog(context);
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Tạo Voucher'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // TabBar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: TabBar(
                      labelColor: Colors.white,
                      unselectedLabelColor: Colors.white.withValues(alpha: 0.4),
                      indicatorColor: const Color(0xFF6C63FF),
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: const Color(0xFF6C63FF).withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFF6C63FF).withValues(alpha: 0.5)),
                      ),
                      labelStyle: const TextStyle(
                          fontWeight: FontWeight.w700, fontSize: 13),
                      dividerColor: Colors.transparent,
                      tabs: const [
                        Tab(text: 'Quà tặng hiện vật'),
                        Tab(text: 'Danh sách Vouchers (API)'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Expanded(
                    child: TabBarView(
                      children: [
                        // Tab 1: Quà tặng mẫu
                        Column(
                          children: [
                            _buildFilterBar(controller),
                            const SizedBox(height: 16),
                            Expanded(
                              child: controller.isLoading
                                  ? const LoadingIndicator(message: 'Đang tải danh sách ưu đãi...')
                                  : controller.filteredRewards.isEmpty
                                      ? const Center(child: Text('Không tìm thấy phần thưởng nào.'))
                                      : _buildGridOrList(context, controller.filteredRewards),
                            ),
                          ],
                        ),
                        // Tab 2: Vouchers thật
                        Column(
                          children: [
                            _buildFilterBar(controller),
                            const SizedBox(height: 16),
                            Expanded(
                              child: controller.isLoading
                                  ? const LoadingIndicator(message: 'Đang tải danh sách vouchers...')
                                  : controller.filteredVouchers.isEmpty
                                      ? const Center(child: Text('Không tìm thấy voucher nào từ máy chủ.'))
                                      : _buildVouchersList(context, controller.filteredVouchers),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterBar(RewardsController controller) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Tìm kiếm phần thưởng theo tên...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: controller.searchRewards,
          ),
        ),
      ],
    );
  }

  Widget _buildGridOrList(BuildContext context, List<RewardEntity> rewards) {
    int crossAxisCount = 3;
    if (context.isMobile) {
      crossAxisCount = 1;
    } else if (context.isTablet) {
      crossAxisCount = 2;
    }

    // Dùng LayoutBuilder + Wrap để card tự co theo nội dung (không có khoảng trống thừa)
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 16.0;
        final totalSpacing = spacing * (crossAxisCount - 1);
        final itemWidth = (constraints.maxWidth - totalSpacing) / crossAxisCount;
        return SingleChildScrollView(
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: rewards.map((reward) {
              return SizedBox(
                width: itemWidth,
                child: _buildRewardCard(context, reward),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildRewardCard(BuildContext context, RewardEntity reward) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min, // Tự co theo nội dung
        children: [
          // Hình ảnh phần thưởng - chiều cao cố định
          SizedBox(
            height: 130,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  reward.imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.white.withValues(alpha: 0.05),
                    child: Icon(
                      Icons.card_giftcard_rounded,
                      size: 50,
                      color: theme.primaryColor.withValues(alpha: 0.4),
                    ),
                  ),
                ),
                // Gradient overlay dưới hình
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.5),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF6C63FF), Color(0xFF48CAE4)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      '${reward.pointsRequired} pts',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Nội dung - không dùng Flexible, tự co theo chiều cao nội dung
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  reward.title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  reward.description,
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.5)),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStockText(reward.stock),
                    _buildStatusChip(reward.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Hạn: ${reward.expiryDate}',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.35)),
                  overflow: TextOverflow.ellipsis,
                ),
                const Divider(height: 16, color: Colors.white12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined,
                          color: Colors.blue, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        final controller = context.read<RewardsController>();
                        final voucher = controller.vouchers.firstWhere(
                          (v) => v.id == reward.id,
                          orElse: () => controller.vouchers.first, // Fallback nếu không khớp
                        );
                        _showAddVoucherDialog(context, voucher: voucher);
                      },
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Colors.redAccent, size: 18),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () {
                        final controller = context.read<RewardsController>();
                        final voucher = controller.vouchers.firstWhere(
                          (v) => v.id == reward.id,
                          orElse: () => controller.vouchers.first,
                        );
                        _showDeleteVoucherConfirmDialog(context, voucher);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockText(int stock) {
    if (stock == 0) {
      return const Text('Đã hết quà', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12));
    }
    return Text('Còn lại: $stock', style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 12));
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String text;
    switch (status) {
      case 'ACTIVE':
        color = Colors.green;
        text = 'Đang áp dụng';
        break;
      case 'OUT_OF_STOCK':
        color = Colors.orange;
        text = 'Hết hàng';
        break;
      default:
        color = Colors.grey;
        text = 'Tạm dừng';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }



  // Widget hiển thị danh sách Vouchers (lấy từ API) dạng Table trên Desktop, ListView trên Mobile
  Widget _buildVouchersList(BuildContext context, List<dynamic> vouchers) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
          headingRowColor: WidgetStateProperty.all(theme.primaryColor.withOpacity(0.05)),
          columns: const [
            DataColumn(label: Text('Mã Code', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Tiêu đề ưu đãi', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Loại giảm giá', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Giá trị giảm', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Điểm quy đổi', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Số lượng kho', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Hạn sử dụng', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
            DataColumn(label: Text('Hành động', style: TextStyle(fontWeight: FontWeight.bold))),
          ],
          rows: vouchers.map((v) {
            final validToDate = v.validTo.toString().split('T')[0];
            return DataRow(
              cells: [
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      v.code,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
                    ),
                  ),
                ),
                DataCell(Text(v.title, style: const TextStyle(fontWeight: FontWeight.w600))),
                DataCell(Text(v.discountType == 'FIXED' ? 'Giảm tiền mặt' : 'Giảm %')),
                DataCell(Text(v.discountType == 'FIXED' ? '${v.discountValue}đ' : '${v.discountValue}%')),
                DataCell(Text('${v.pointCost} điểm')),
                DataCell(Text('${v.stockQuantity} voucher')),
                DataCell(Text(validToDate)),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: v.isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      v.isActive ? 'Đang hoạt động' : 'Tạm ngưng',
                      style: TextStyle(
                        color: v.isActive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                        onPressed: () => _showAddVoucherDialog(context, voucher: v),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () => _showDeleteVoucherConfirmDialog(context, v),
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

  void _showAddVoucherDialog(BuildContext context, {dynamic voucher}) {
    final isEdit = voucher != null;
    final codeController = TextEditingController(text: voucher?.code ?? '');
    final titleController = TextEditingController(text: voucher?.title ?? '');
    final discountValController = TextEditingController(text: voucher?.discountValue?.toString() ?? '');
    final maxDiscountController = TextEditingController(text: voucher?.maxDiscount?.toString() ?? '');
    final pointCostController = TextEditingController(text: voucher?.pointCost?.toString() ?? '');
    final stockQtyController = TextEditingController(text: voucher?.stockQuantity?.toString() ?? '');
    String initialValidFrom = voucher?.validFrom ?? DateTime.now().toIso8601String().split('.')[0];
    if (initialValidFrom.endsWith('Z')) {
      initialValidFrom = initialValidFrom.substring(0, initialValidFrom.length - 1);
    }
    final validFromController = TextEditingController(text: initialValidFrom);

    String initialValidTo = voucher?.validTo ?? DateTime.now().add(const Duration(days: 30)).toIso8601String().split('.')[0];
    if (initialValidTo.endsWith('Z')) {
      initialValidTo = initialValidTo.substring(0, initialValidTo.length - 1);
    }
    final validToController = TextEditingController(text: initialValidTo);
    final expiryDaysController = TextEditingController(text: voucher?.expiryDays?.toString() ?? '30');

    String selectedDiscountType = voucher?.discountType ?? 'FIXED';
    bool selectedIsActive = voucher?.isActive ?? true;

    // Danh sách hạng thành viên đã chọn
    final List<int> selectedTiers = voucher != null 
        ? List<int>.from(voucher.applicableTiers) 
        : [];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final tiers = context.read<PointRulesController>().tiers;
            final displayTiers = tiers.isNotEmpty
                ? tiers
                : [
                    TierEntity(id: '1', tierName: 'Thành viên Bạc', minPoints: 0, pointMultiplier: 1.0, colorCode: '#CCCCCC'),
                    TierEntity(id: '2', tierName: 'Thành viên Vàng', minPoints: 1000, pointMultiplier: 1.2, colorCode: '#FFD700'),
                    TierEntity(id: '3', tierName: 'Thành viên Kim cương', minPoints: 5000, pointMultiplier: 1.5, colorCode: '#E5E4E2'),
                  ];

            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E38),
              title: Text(
                isEdit ? 'Cập nhật chương trình Voucher' : 'Tạo mới chương trình Voucher',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomTextField(controller: codeController, labelText: 'Mã Voucher (Code)'),
                      const SizedBox(height: 12),
                      CustomTextField(controller: titleController, labelText: 'Tiêu đề ưu đãi'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: selectedDiscountType,
                        dropdownColor: const Color(0xFF1E1E38),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Loại giảm giá',
                          labelStyle: TextStyle(color: Colors.white60),
                          border: OutlineInputBorder(),
                          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'FIXED', child: Text('Giảm số tiền mặt (VND)', style: TextStyle(color: Colors.white))),
                          DropdownMenuItem(value: 'PERCENTAGE', child: Text('Giảm theo phần trăm (%)', style: TextStyle(color: Colors.white))),
                        ],
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedDiscountType = val);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: discountValController,
                              labelText: 'Giá trị giảm',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              controller: maxDiscountController,
                              labelText: 'Giảm tối đa',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: pointCostController,
                              labelText: 'Điểm quy đổi',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: CustomTextField(
                              controller: stockQtyController,
                              labelText: 'Số lượng phát hành',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(controller: validFromController, labelText: 'Ngày bắt đầu (ISO)'),
                      const SizedBox(height: 12),
                      CustomTextField(controller: validToController, labelText: 'Ngày kết thúc (ISO)'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextField(
                              controller: expiryDaysController,
                              labelText: 'Hạn dùng sau khi đổi (Ngày)',
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<bool>(
                              value: selectedIsActive,
                              dropdownColor: const Color(0xFF1E1E38),
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Trạng thái hoạt động',
                                labelStyle: TextStyle(color: Colors.white60),
                                border: OutlineInputBorder(),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white30)),
                              ),
                              items: const [
                                DropdownMenuItem(value: true, child: Text('Kích hoạt', style: TextStyle(color: Colors.white))),
                                DropdownMenuItem(value: false, child: Text('Tạm khóa', style: TextStyle(color: Colors.white))),
                              ],
                              onChanged: (val) {
                                if (val != null) setDialogState(() => selectedIsActive = val);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Hạng thành viên áp dụng:',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...displayTiers.map((tier) {
                        final tierIntId = int.tryParse(tier.id) ?? 0;
                        final isChecked = selectedTiers.contains(tierIntId);
                        return CheckboxListTile(
                          title: Text(
                            tier.tierName,
                            style: const TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                          activeColor: const Color(0xFF6C63FF),
                          checkColor: Colors.white,
                          value: isChecked,
                          onChanged: (bool? checked) {
                            setDialogState(() {
                              if (checked == true) {
                                if (!selectedTiers.contains(tierIntId)) {
                                  selectedTiers.add(tierIntId);
                                }
                              } else {
                                selectedTiers.remove(tierIntId);
                              }
                            });
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                          contentPadding: EdgeInsets.zero,
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Hủy', style: TextStyle(color: Colors.white70)),
                ),
                TextButton(
                  onPressed: () async {
                    final controller = context.read<RewardsController>();
                    bool success = false;

                    if (isEdit) {
                      success = await controller.updateVoucher(
                        voucher.id,
                        code: codeController.text.trim(),
                        title: titleController.text.trim(),
                        discountType: selectedDiscountType,
                        discountValue: int.tryParse(discountValController.text) ?? 0,
                        maxDiscount: int.tryParse(maxDiscountController.text) ?? 0,
                        pointCost: int.tryParse(pointCostController.text) ?? 0,
                        stockQuantity: int.tryParse(stockQtyController.text) ?? 0,
                        applicableTiers: selectedTiers,
                        validFrom: validFromController.text.trim(),
                        validTo: validToController.text.trim(),
                        expiryDays: int.tryParse(expiryDaysController.text) ?? 30,
                        isActive: selectedIsActive,
                      );
                    } else {
                      success = await controller.createVoucher(
                        code: codeController.text.trim(),
                        title: titleController.text.trim(),
                        discountType: selectedDiscountType,
                        discountValue: int.tryParse(discountValController.text) ?? 0,
                        maxDiscount: int.tryParse(maxDiscountController.text) ?? 0,
                        pointCost: int.tryParse(pointCostController.text) ?? 0,
                        stockQuantity: int.tryParse(stockQtyController.text) ?? 0,
                        applicableTiers: selectedTiers,
                        validFrom: validFromController.text.trim(),
                        validTo: validToController.text.trim(),
                        expiryDays: int.tryParse(expiryDaysController.text) ?? 30,
                        isActive: selectedIsActive,
                      );
                    }

                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(success
                              ? (isEdit ? 'Cập nhật Voucher thành công!' : 'Tạo mới Voucher thành công!')
                              : (isEdit ? 'Cập nhật Voucher thất bại!' : 'Tạo mới Voucher thất bại!')),
                          backgroundColor: success ? Colors.green : Colors.red,
                        ),
                      );
                    }
                  },
                  child: Text(isEdit ? 'Cập nhật' : 'Tạo mới', style: const TextStyle(color: Color(0xFF6C63FF), fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showDeleteVoucherConfirmDialog(BuildContext context, dynamic voucher) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận vô hiệu hóa'),
        content: Text('Bạn có chắc chắn muốn vô hiệu hóa chương trình Voucher "${voucher.title}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Hủy')),
          TextButton(
            onPressed: () async {
              final controller = context.read<RewardsController>();
              final success = await controller.deleteVoucher(voucher.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Vô hiệu hóa Voucher thành công!' : 'Vô hiệu hóa Voucher thất bại!'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Vô hiệu hóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// lib/features/point_rules/presentation/screens/point_rules_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/point_rule_entity.dart';
import '../controllers/point_rules_controller.dart';

class PointRulesScreen extends StatefulWidget {
  const PointRulesScreen({super.key});

  @override
  State<PointRulesScreen> createState() => _PointRulesScreenState();
}

class _PointRulesScreenState extends State<PointRulesScreen> {
  final _formKey = GlobalKey<FormState>();
  final _conversionAmountController = TextEditingController();
  final _pointsEarnedController = TextEditingController();
  final _signUpBonusController = TextEditingController();
  final _birthdayBonusController = TextEditingController();
  final _maxPointsPerOrderController = TextEditingController();
  bool _enableExpiry = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final controller = context.read<PointRulesController>();
      await controller.loadRules();
      if (controller.rule != null) {
        _populateFields(controller.rule!);
      }
    });
  }

  void _populateFields(PointRuleEntity rule) {
    _conversionAmountController.text = rule.conversionAmount.toString();
    _pointsEarnedController.text = rule.pointsEarned.toString();
    _signUpBonusController.text = rule.signUpBonus.toString();
    _birthdayBonusController.text = rule.birthdayBonus.toString();
    _maxPointsPerOrderController.text = rule.maxPointsPerOrder.toString();
    setState(() {
      _enableExpiry = rule.enablePointsExpiry;
    });
  }

  @override
  void dispose() {
    _conversionAmountController.dispose();
    _pointsEarnedController.dispose();
    _signUpBonusController.dispose();
    _birthdayBonusController.dispose();
    _maxPointsPerOrderController.dispose();
    super.dispose();
  }

  void _saveSettings() async {
    if (_formKey.currentState!.validate()) {
      final controller = context.read<PointRulesController>();
      final updatedRule = PointRuleEntity(
        conversionAmount: int.parse(_conversionAmountController.text),
        pointsEarned: int.parse(_pointsEarnedController.text),
        signUpBonus: int.parse(_signUpBonusController.text),
        birthdayBonus: int.parse(_birthdayBonusController.text),
        maxPointsPerOrder: int.parse(_maxPointsPerOrderController.text),
        enablePointsExpiry: _enableExpiry,
      );

      await controller.updateRules(updatedRule);

      if (mounted && controller.isSuccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lưu quy tắc tích điểm thành công!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Consumer<PointRulesController>(
          builder: (context, controller, _) {
            if (controller.isLoading && controller.rule == null) {
              return const LoadingIndicator(
                message: 'Đang tải cấu hình quy tắc...',
              );
            }

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Cấu hình quy tắc & Hạng thành viên',
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 26),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thiết lập tỷ lệ tích điểm mua hàng, quản lý chính sách khuyến mãi điểm và các phân hạng thành viên.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),

                  TabBar(
                    labelColor: theme.primaryColor,
                    unselectedLabelColor: Colors.grey,
                    indicatorColor: theme.primaryColor,
                    tabs: const [
                      Tab(text: 'Quy tắc tích điểm'),
                      Tab(text: 'Hạng thành viên (Tiers)'),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Expanded(
                    child: TabBarView(
                      children: [
                        // Tab 1: Quy tắc tích điểm
                        SingleChildScrollView(
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(24.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Tỷ lệ quy đổi tiêu chuẩn',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color: theme.primaryColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const SizedBox(height: 20),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: CustomTextField(
                                                controller:
                                                    _conversionAmountController,
                                                labelText:
                                                    'Mỗi khi chi tiêu (VND)',
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                            ),
                                            const SizedBox(width: 24),
                                            const Icon(
                                              Icons.arrow_forward,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 24),
                                            Expanded(
                                              child: CustomTextField(
                                                controller:
                                                    _pointsEarnedController,
                                                labelText: 'Nhận được (Điểm)',
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 24),

                                Card(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(24.0),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Các sự kiện thưởng điểm đặc biệt',
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                                color: theme.primaryColor,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const SizedBox(height: 24),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: CustomTextField(
                                                controller:
                                                    _signUpBonusController,
                                                labelText:
                                                    'Tặng điểm khi đăng ký mới',
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                            ),
                                            const SizedBox(width: 24),
                                            Expanded(
                                              child: CustomTextField(
                                                controller:
                                                    _birthdayBonusController,
                                                labelText:
                                                    'Tặng điểm dịp sinh nhật',
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 24),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: CustomTextField(
                                                controller:
                                                    _maxPointsPerOrderController,
                                                labelText:
                                                    'Điểm thưởng tối đa trên mỗi đơn hàng',
                                                keyboardType:
                                                    TextInputType.number,
                                              ),
                                            ),
                                            const SizedBox(width: 24),
                                            Expanded(
                                              child: SwitchListTile(
                                                title: const Text(
                                                  'Giới hạn hạn sử dụng điểm',
                                                ),
                                                subtitle: const Text(
                                                  'Điểm tự động hết hạn sau 1 năm.',
                                                ),
                                                value: _enableExpiry,
                                                onChanged: (val) {
                                                  setState(() {
                                                    _enableExpiry = val;
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: ElevatedButton.icon(
                                    onPressed: controller.isLoading
                                        ? null
                                        : _saveSettings,
                                    icon: controller.isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                        : const Icon(Icons.save_outlined),
                                    label: const Text('Lưu cấu hình'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: theme.primaryColor,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Tab 2: Danh sách Hạng thành viên (Tiers)
                        controller.tiers.isEmpty
                            ? const Center(
                                child: Text(
                                  'Không tìm thấy cấu hình hạng thành viên nào.',
                                ),
                              )
                            : Card(
                                clipBehavior: Clip.antiAlias,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: SingleChildScrollView(
                                    child: DataTable(
                                      headingRowColor: WidgetStateProperty.all(
                                        theme.primaryColor.withOpacity(0.05),
                                      ),
                                      columns: const [
                                        DataColumn(
                                          label: Text(
                                            'ID',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Tên hạng',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Số điểm tối thiểu',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Hệ số nhân điểm (Multiplier)',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Màu hiển thị',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'Hành động',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                      rows: controller.tiers.map((tier) {
                                        return DataRow(
                                          cells: [
                                            DataCell(Text(tier.id)),
                                            DataCell(
                                              Text(
                                                tier.tierName,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              Text('${tier.minPoints} điểm'),
                                            ),
                                            DataCell(
                                              Text('x${tier.pointMultiplier}'),
                                            ),
                                            DataCell(
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 16,
                                                    height: 16,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color: Color(
                                                        int.parse(
                                                          tier.colorCode
                                                              .replaceFirst(
                                                                '#',
                                                                '0xff',
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(tier.colorCode),
                                                ],
                                              ),
                                            ),
                                            DataCell(
                                              IconButton(
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                  color: Colors.blue,
                                                ),
                                                onPressed: () =>
                                                    _showEditTierDialog(
                                                      context,
                                                      tier,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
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

  void _showEditTierDialog(BuildContext context, dynamic tier) {
    final nameController = TextEditingController(text: tier.tierName);
    final minPointsController = TextEditingController(
      text: tier.minPoints.toString(),
    );
    final multiplierController = TextEditingController(
      text: tier.pointMultiplier.toString(),
    );
    final colorController = TextEditingController(text: tier.colorCode);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cập nhật hạng thành viên'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(
                  controller: nameController,
                  labelText: 'Tên hạng',
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: minPointsController,
                  labelText: 'Số điểm tối thiểu',
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: multiplierController,
                  labelText: 'Hệ số nhân điểm (Multiplier)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: colorController,
                  labelText: 'Mã màu hiển thị (Hex)',
                ),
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
            onPressed: () async {
              final controller = context.read<PointRulesController>();
              final success = await controller.updateTier(
                tier.id,
                tierName: nameController.text.trim(),
                minPoints: int.tryParse(minPointsController.text) ?? 0,
                pointMultiplier:
                    double.tryParse(multiplierController.text) ?? 1.0,
                colorCode: colorController.text.trim(),
              );

              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Cập nhật hạng thành viên thành công!'
                          : 'Cập nhật hạng thành viên thất bại!',
                    ),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Cập nhật'),
          ),
        ],
      ),
    );
  }
}

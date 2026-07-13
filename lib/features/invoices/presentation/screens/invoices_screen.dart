// lib/features/invoices/presentation/screens/invoices_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/loading_indicator.dart';
import '../../domain/entities/invoice_entity.dart';
import '../controllers/invoice_controller.dart';

class InvoicesScreen extends StatefulWidget {
  const InvoicesScreen({super.key});

  @override
  State<InvoicesScreen> createState() => _InvoicesScreenState();
}

class _InvoicesScreenState extends State<InvoicesScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvoiceController>().loadInvoices();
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
      body: Consumer<InvoiceController>(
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
                          'Quản lý hóa đơn',
                          style: theme.textTheme.titleLarge?.copyWith(fontSize: 26, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tra cứu danh sách hóa đơn, doanh thu chi tiết và trạng thái thanh toán.',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Lọc & Tìm kiếm
                _buildFilterBar(context, controller),
                const SizedBox(height: 16),

                // Nội dung chính
                Expanded(
                  child: controller.isLoading
                      ? const LoadingIndicator(message: 'Đang tải danh sách hóa đơn...')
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
                                    onPressed: () => controller.loadInvoices(),
                                    icon: const Icon(Icons.refresh),
                                    label: const Text('Thử lại'),
                                  ),
                                ],
                              ),
                            )
                          : controller.invoices.isEmpty
                              ? const Center(child: Text('Không tìm thấy hóa đơn nào.'))
                              : Responsive(
                                  mobile: _buildListView(
                                    context,
                                    controller.invoices.where((inv) => inv.status != 'DRAFT').toList(),
                                  ),
                                  tablet: _buildTableView(
                                    context,
                                    controller.invoices.where((inv) => inv.status != 'DRAFT').toList(),
                                  ),
                                  desktop: _buildTableView(
                                    context,
                                    controller.invoices.where((inv) => inv.status != 'DRAFT').toList(),
                                  ),
                                ),
                ),

                // Phân trang
                if (controller.invoices.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildPaginationBar(controller),
                ]
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context, InvoiceController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final bool isCompact = constraints.maxWidth < 750;
              
              if (isCompact) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CustomTextField(
                      controller: _searchController,
                      labelText: 'Tìm kiếm hóa đơn',
                      hintText: 'Nhập mã hóa đơn...',
                      prefixIcon: Icons.search,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: controller.selectedStatus,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Trạng thái',
                        border: OutlineInputBorder(),
                      ),
                      dropdownColor: const Color(0xFF1E1B3A),
                      style: const TextStyle(color: Colors.white),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Tất cả trạng thái')),
                        DropdownMenuItem(value: 'COMPLETED', child: Text('Đã thanh toán (COMPLETED)')),
                        DropdownMenuItem(value: 'CANCELLED', child: Text('Đã hủy (CANCELLED)')),
                      ],
                      onChanged: (val) {
                        controller.setStatus(val);
                      },
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.date_range),
                      label: Text(
                        controller.startDate == null
                            ? 'Chọn khoảng ngày'
                            : '${controller.startDate!.day}/${controller.startDate!.month} - ${controller.endDate!.day}/${controller.endDate!.month}',
                      ),
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2025),
                          lastDate: DateTime(2030),
                          initialDateRange: controller.startDate != null
                              ? DateTimeRange(start: controller.startDate!, end: controller.endDate!)
                              : null,
                        );
                        if (picked != null) {
                          controller.setDateRange(picked.start, picked.end);
                        }
                      },
                    ),
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: CustomTextField(
                      controller: _searchController,
                      labelText: 'Tìm kiếm hóa đơn',
                      hintText: 'Nhập mã hóa đơn...',
                      prefixIcon: Icons.search,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<String>(
                      initialValue: controller.selectedStatus,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Trạng thái',
                        border: OutlineInputBorder(),
                      ),
                      dropdownColor: const Color(0xFF1E1B3A),
                      style: const TextStyle(color: Colors.white),
                      items: const [
                        DropdownMenuItem(value: null, child: Text('Tất cả trạng thái')),
                        DropdownMenuItem(value: 'COMPLETED', child: Text('Đã thanh toán (COMPLETED)')),
                        DropdownMenuItem(value: 'CANCELLED', child: Text('Đã hủy (CANCELLED)')),
                      ],
                      onChanged: (val) {
                        controller.setStatus(val);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Nút lọc ngày
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.date_range),
                    label: Text(
                      controller.startDate == null
                          ? 'Chọn ngày'
                          : '${controller.startDate!.day}/${controller.startDate!.month} - ${controller.endDate!.day}/${controller.endDate!.month}',
                    ),
                    onPressed: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2025),
                        lastDate: DateTime(2030),
                        initialDateRange: controller.startDate != null
                            ? DateTimeRange(start: controller.startDate!, end: controller.endDate!)
                            : null,
                      );
                      if (picked != null) {
                        controller.setDateRange(picked.start, picked.end);
                      }
                    },
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Đặt lại bộ lọc'),
                onPressed: () {
                  _searchController.clear();
                  controller.resetFilters();
                  controller.loadInvoices();
                },
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6C63FF),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                icon: const Icon(Icons.filter_list),
                label: const Text('Áp dụng lọc'),
                onPressed: () {
                  controller.setSearchQuery(_searchController.text);
                  controller.loadInvoices();
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildTableView(BuildContext context, List<InvoiceEntity> invoices) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(Colors.white.withValues(alpha: 0.05)),
              columns: const [
                DataColumn(label: Text('Mã hóa đơn', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Nhánh', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Nhân viên', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Thành viên', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Thành tiền', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.bold))),
                DataColumn(label: Text('Ngày tạo', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: invoices.map((inv) {
                return DataRow(
                  cells: [
                    DataCell(
                      InkWell(
                        onTap: () => _showInvoiceDetailDialog(context, inv.id),
                        child: Text(
                          inv.invoiceCode,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                    DataCell(Text(inv.branchName)),
                    DataCell(Text(inv.employeeName)),
                    DataCell(Text(inv.memberName)),
                    DataCell(Text('${_formatCurrency(inv.finalAmount)} đ')),
                    DataCell(_buildStatusChip(inv.status)),
                    DataCell(Text(_formatDateTime(inv.createdAt))),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListView(BuildContext context, List<InvoiceEntity> invoices) {
    return ListView.builder(
      itemCount: invoices.length,
      itemBuilder: (context, idx) {
        final inv = invoices[idx];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: Colors.white.withValues(alpha: 0.04),
          child: ListTile(
            onTap: () => _showInvoiceDetailDialog(context, inv.id),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  inv.invoiceCode,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueAccent,
                    decoration: TextDecoration.underline,
                  ),
                ),
                _buildStatusChip(inv.status),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text('Nhân viên: ${inv.employeeName} | Thành viên: ${inv.memberName}'),
                const SizedBox(height: 4),
                Text('Thời gian: ${_formatDateTime(inv.createdAt)}'),
              ],
            ),
            trailing: Text(
              '${_formatCurrency(inv.finalAmount)} đ',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'COMPLETED':
        color = Colors.green;
        break;
      case 'CANCELLED':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPaginationBar(InvoiceController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Hiển thị trang ${controller.currentPage} / ${controller.pagination.pages} (Tổng số ${controller.pagination.total} hóa đơn)',
          style: const TextStyle(fontSize: 13, color: Colors.grey),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 16),
              onPressed: controller.currentPage > 1 ? () => controller.prevPage() : null,
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios, size: 16),
              onPressed: controller.currentPage < controller.pagination.pages ? () => controller.nextPage() : null,
            ),
          ],
        )
      ],
    );
  }

  String _formatCurrency(int val) {
    return val.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
  }

  String _formatDateTime(String isoStr) {
    try {
      final parsed = DateTime.parse(isoStr).toLocal();
      return '${parsed.day.toString().padLeft(2, '0')}/${parsed.month.toString().padLeft(2, '0')}/${parsed.year} ${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return isoStr;
    }
  }

  void _showInvoiceDetailDialog(BuildContext context, int invoiceId) {
    final controller = context.read<InvoiceController>();
    controller.loadInvoiceDetail(invoiceId);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: const Color(0xFF1E1B3A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 600,
            padding: const EdgeInsets.all(24),
            child: Consumer<InvoiceController>(
              builder: (context, c, _) {
                if (c.isLoadingDetail) {
                  return const SizedBox(
                    height: 200,
                    child: Center(
                      child: CircularProgressIndicator(color: Color(0xFF6C63FF)),
                    ),
                  );
                }

                final inv = c.selectedInvoice;
                if (inv == null) {
                  return SizedBox(
                    height: 200,
                    child: Center(
                      child: Text(
                        c.errorMessage ?? 'Không thể tải chi tiết hóa đơn.',
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Dialog
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Chi tiết hóa đơn: ${inv.invoiceCode}',
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white70),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const Divider(color: Colors.white24, height: 24),

                      // Thông tin cơ bản
                      _buildDetailRow('Nhánh:', inv.branchName),
                      _buildDetailRow('Nhân viên:', inv.employeeName),
                      _buildDetailRow('Bàn số:', inv.tableNumber),
                      _buildDetailRow('Khách hàng:', inv.memberName),
                      _buildDetailRow('Số điện thoại:', inv.memberPhone),
                      _buildDetailRow('Thời gian:', _formatDateTime(inv.createdAt)),
                      _buildDetailRow('Trạng thái:', inv.status),
                      const SizedBox(height: 16),

                      // Danh sách sản phẩm mua
                      const Text(
                        'Danh sách sản phẩm:',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Table(
                          columnWidths: const {
                            0: FlexColumnWidth(4),
                            1: FlexColumnWidth(1),
                            2: FlexColumnWidth(2),
                            3: FlexColumnWidth(2),
                          },
                          children: [
                            TableRow(
                              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white24))),
                              children: const [
                                Padding(padding: EdgeInsets.all(8.0), child: Text('Tên món', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold))),
                                Padding(padding: EdgeInsets.all(8.0), child: Text('SL', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
                                Padding(padding: EdgeInsets.all(8.0), child: Text('Đơn giá', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                                Padding(padding: EdgeInsets.all(8.0), child: Text('Tổng cộng', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold), textAlign: TextAlign.right)),
                              ],
                            ),
                            ...inv.details.map((item) {
                              final itemTotal = item.quantity * item.unitPrice;
                              return TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.all(8.0), child: Text(item.productName, style: const TextStyle(color: Colors.white))),
                                  Padding(padding: const EdgeInsets.all(8.0), child: Text('${item.quantity}', style: const TextStyle(color: Colors.white), textAlign: TextAlign.center)),
                                  Padding(padding: const EdgeInsets.all(8.0), child: Text('${_formatCurrency(item.unitPrice)}đ', style: const TextStyle(color: Colors.white), textAlign: TextAlign.right)),
                                  Padding(padding: const EdgeInsets.all(8.0), child: Text('${_formatCurrency(itemTotal)}đ', style: const TextStyle(color: Colors.white), textAlign: TextAlign.right)),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tính toán tổng tiền
                      _buildSummaryRow('Tạm tính:', '${_formatCurrency(inv.subTotal)} đ'),
                      _buildSummaryRow('Giảm giá thành viên:', '- ${_formatCurrency(inv.discountAmount)} đ'),
                      _buildSummaryRow('Giảm voucher:', '- ${_formatCurrency(inv.voucherDiscount)} đ'),
                      const Divider(color: Colors.white24),
                      _buildSummaryRow(
                        'TỔNG CỘNG:',
                        '${_formatCurrency(inv.finalAmount)} đ',
                        isTotal: true,
                      ),
                      
                      // Nút Hủy hóa đơn
                      if (inv.status != 'CANCELLED') ...[
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon: const Icon(Icons.cancel_outlined),
                            label: const Text(
                              'Hủy hóa đơn này',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            onPressed: () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: const Color(0xFF1E1B3A),
                                  title: const Text('Xác nhận hủy', style: TextStyle(color: Colors.white)),
                                  content: const Text(
                                    'Bạn có chắc chắn muốn hủy hóa đơn này không? Trạng thái sẽ được cập nhật thành CANCELLED.',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Quay lại'),
                                    ),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Hủy hóa đơn'),
                                    ),
                                  ],
                                ),
                              );

                              if (confirm == true) {
                                final success = await c.updateInvoiceStatus(inv.id, 'CANCELLED');
                                if (context.mounted) {
                                  Navigator.pop(context); // Đóng Dialog chi tiết
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        success
                                            ? 'Đã hủy hóa đơn thành công!'
                                            : 'Gặp lỗi khi hủy hóa đơn: ${c.errorMessage}',
                                      ),
                                      backgroundColor: success ? Colors.green : Colors.redAccent,
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.white60, fontSize: 13)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isTotal ? const Color(0xFF6C63FF) : Colors.white70,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 13,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal ? const Color(0xFF6C63FF) : Colors.white,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.bold,
              fontSize: isTotal ? 16 : 13,
            ),
          ),
        ],
      ),
    );
  }
}

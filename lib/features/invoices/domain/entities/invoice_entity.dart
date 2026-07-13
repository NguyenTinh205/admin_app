// lib/features/invoices/domain/entities/invoice_entity.dart

class InvoiceEntity {
  final int id;
  final String invoiceCode;
  final int subTotal;
  final int discountAmount;
  final int voucherDiscount;
  final int finalAmount;
  final String status;
  final String createdAt;
  final String branchName;
  final String employeeName;
  final String memberName;

  InvoiceEntity({
    required this.id,
    required this.invoiceCode,
    required this.subTotal,
    required this.discountAmount,
    required this.voucherDiscount,
    required this.finalAmount,
    required this.status,
    required this.createdAt,
    required this.branchName,
    required this.employeeName,
    required this.memberName,
  });

  factory InvoiceEntity.fromJson(Map<String, dynamic> json) {
    return InvoiceEntity(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      invoiceCode: json['invoice_code']?.toString() ?? '',
      subTotal: int.tryParse(json['sub_total']?.toString() ?? '') ?? 0,
      discountAmount: int.tryParse(json['discount_amount']?.toString() ?? '') ?? 0,
      voucherDiscount: int.tryParse(json['voucher_discount']?.toString() ?? '') ?? 0,
      finalAmount: int.tryParse(json['final_amount']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? 'DRAFT',
      createdAt: json['created_at']?.toString() ?? '',
      branchName: json['branch_name']?.toString() ?? 'Mặc định',
      employeeName: json['employee_name']?.toString() ?? 'Hệ thống',
      memberName: json['member_name']?.toString() ?? 'Khách vãng lai',
    );
  }
}

class InvoicePagination {
  final int total;
  final int page;
  final int limit;
  final int pages;

  InvoicePagination({
    required this.total,
    required this.page,
    required this.limit,
    required this.pages,
  });

  factory InvoicePagination.fromJson(Map<String, dynamic> json) {
    return InvoicePagination(
      total: int.tryParse(json['total']?.toString() ?? '') ?? 0,
      page: int.tryParse(json['page']?.toString() ?? '') ?? 1,
      limit: int.tryParse(json['limit']?.toString() ?? '') ?? 10,
      pages: int.tryParse(json['pages']?.toString() ?? '') ?? 1,
    );
  }

  factory InvoicePagination.empty() {
    return InvoicePagination(total: 0, page: 1, limit: 10, pages: 1);
  }
}

class InvoiceListResult {
  final List<InvoiceEntity> invoices;
  final InvoicePagination pagination;

  InvoiceListResult({
    required this.invoices,
    required this.pagination,
  });
}

class InvoiceItemEntity {
  final int id;
  final String productName;
  final int quantity;
  final int unitPrice;

  InvoiceItemEntity({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  factory InvoiceItemEntity.fromJson(Map<String, dynamic> json) {
    return InvoiceItemEntity(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      productName: json['product_name']?.toString() ?? '',
      quantity: int.tryParse(json['quantity']?.toString() ?? '') ?? 0,
      unitPrice: int.tryParse(json['unit_price']?.toString() ?? '') ?? 0,
    );
  }
}

class InvoiceDetailEntity {
  final int id;
  final String invoiceCode;
  final int subTotal;
  final int discountAmount;
  final int voucherDiscount;
  final int finalAmount;
  final String status;
  final String tableNumber;
  final String createdAt;
  final String branchName;
  final String employeeName;
  final String memberName;
  final String memberPhone;
  final List<InvoiceItemEntity> details;

  InvoiceDetailEntity({
    required this.id,
    required this.invoiceCode,
    required this.subTotal,
    required this.discountAmount,
    required this.voucherDiscount,
    required this.finalAmount,
    required this.status,
    required this.tableNumber,
    required this.createdAt,
    required this.branchName,
    required this.employeeName,
    required this.memberName,
    required this.memberPhone,
    required this.details,
  });

  factory InvoiceDetailEntity.fromJson(Map<String, dynamic> json) {
    final list = json['details'] as List<dynamic>? ?? [];
    final items = list.map((e) => InvoiceItemEntity.fromJson(e as Map<String, dynamic>)).toList();

    return InvoiceDetailEntity(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      invoiceCode: json['invoice_code']?.toString() ?? '',
      subTotal: int.tryParse(json['sub_total']?.toString() ?? '') ?? 0,
      discountAmount: int.tryParse(json['discount_amount']?.toString() ?? '') ?? 0,
      voucherDiscount: int.tryParse(json['voucher_discount']?.toString() ?? '') ?? 0,
      finalAmount: int.tryParse(json['final_amount']?.toString() ?? '') ?? 0,
      status: json['status']?.toString() ?? 'DRAFT',
      tableNumber: json['table_number']?.toString() ?? 'Mang đi/Khác',
      createdAt: json['created_at']?.toString() ?? '',
      branchName: json['branch_name']?.toString() ?? 'Mặc định',
      employeeName: json['employee_name']?.toString() ?? 'Hệ thống',
      memberName: json['member_name']?.toString() ?? 'Khách vãng lai',
      memberPhone: json['member_phone']?.toString() ?? 'N/A',
      details: items,
    );
  }
}

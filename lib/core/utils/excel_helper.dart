// lib/core/utils/excel_helper.dart

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import '../../features/dashboard/domain/entities/revenue_report_entity.dart';

// Import thư viện html an toàn cho Web
import 'package:universal_html/html.dart' as html;

class ExcelHelper {
  /// Xuất báo cáo doanh thu ra file Excel (.xlsx)
  /// Trả về đường dẫn file đã lưu trên Mobile/Desktop, hoặc chuỗi thông báo tải về thành công trên Web.
  static Future<String> exportRevenueReport(List<RevenueReportEntity> data) async {
    if (data.isEmpty) {
      throw Exception('Không có dữ liệu để xuất báo cáo!');
    }

    // 1. Tạo Workbook Excel mới
    final Excel excel = Excel.createExcel();
    
    // Đổi tên sheet mặc định sang 'Báo cáo doanh thu' để thân thiện hơn
    // Đồng thời việc rename giúp xóa bỏ tag <drawing> rỗng tự động tạo gây lỗi XML trên MS Excel.
    final String defaultSheet = excel.sheets.keys.first;
    excel.rename(defaultSheet, 'Báo cáo doanh thu');
    final Sheet sheetObject = excel['Báo cáo doanh thu'];

    // Tiêu đề của các cột (không chứa tiếng Việt có dấu ở phần sheet name/cột để an toàn tuyệt đối)
    final List<String> headers = ['STT', 'Ngay', 'So luong hoa don', 'Doanh thu'];
    sheetObject.appendRow(headers.map((h) => TextCellValue(h)).toList());

    // 2. Điền dữ liệu doanh thu
    int totalInvoices = 0;
    int totalRevenue = 0;

    for (int i = 0; i < data.length; i++) {
      final item = data[i];
      final int stt = i + 1;
      
      totalInvoices += item.invoiceCount;
      totalRevenue += item.totalRevenue;

      final String formattedDate = item.date;

      // Thêm dòng mới vào sheet
      sheetObject.appendRow([
        IntCellValue(stt),
        TextCellValue(formattedDate),
        IntCellValue(item.invoiceCount),
        IntCellValue(item.totalRevenue),
      ]);
    }

    // 3. Thêm dòng tổng kết
    sheetObject.appendRow([
      TextCellValue(''),
      TextCellValue('TONG CONG'),
      IntCellValue(totalInvoices),
      IntCellValue(totalRevenue),
    ]);

    // 4. Thiết lập độ rộng cột để tránh hiển thị ### khi số quá lớn
    sheetObject.setColumnWidth(0, 10.0); // STT
    sheetObject.setColumnWidth(1, 15.0); // Ngay
    sheetObject.setColumnWidth(2, 20.0); // So luong hoa don
    sheetObject.setColumnWidth(3, 25.0); // Doanh thu

    // 5. Lưu và Tải file
    final List<int>? fileBytes = excel.encode();
    if (fileBytes == null) {
      throw Exception('Không thể mã hóa file Excel!');
    }

    final now = DateTime.now();
    final String formattedDateStr = '${now.day.toString().padLeft(2, '0')}${now.month.toString().padLeft(2, '0')}${now.year}';
    final String fileName = 'BAOCAO-$formattedDateStr.xlsx';

    if (kIsWeb) {
      // Logic tải file trên Web
      final blob = html.Blob([fileBytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute("download", fileName)
        ..click();
      html.Url.revokeObjectUrl(url);
      return fileName;
    } else {
      // Logic lưu file trên Mobile / Desktop
      Directory? directory;
      if (Platform.isAndroid) {
        directory = await getExternalStorageDirectory();
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      } else {
        // Desktop (Windows, MacOS, Linux)
        directory = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Không tìm thấy thư mục lưu trữ!');
      }

      final String filePath = '${directory.path}/$fileName';
      final File file = File(filePath);
      await file.writeAsBytes(fileBytes);
      return filePath;
    }
  }
}

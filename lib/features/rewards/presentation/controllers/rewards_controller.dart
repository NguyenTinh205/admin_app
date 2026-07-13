import 'package:flutter/material.dart';
import '../../domain/entities/reward_entity.dart';
import '../../domain/entities/voucher_entity.dart';
import '../../data/repositories/vouchers_repository_impl.dart';

class RewardsController extends ChangeNotifier {
  final VouchersRepository _vouchersRepository;
  bool _isLoading = false;
  List<RewardEntity> _rewards = [];
  List<VoucherEntity> _vouchers = []; // Lưu danh sách Vouchers thực tế
  String _searchQuery = '';

  RewardsController(this._vouchersRepository);

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  List<VoucherEntity> get vouchers => _vouchers;

  List<RewardEntity> get filteredRewards {
    if (_searchQuery.isEmpty) return _rewards;
    return _rewards
        .where((r) => r.title.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  List<VoucherEntity> get filteredVouchers {
    if (_searchQuery.isEmpty) return _vouchers;
    return _vouchers
        .where((v) => v.title.toLowerCase().contains(_searchQuery.toLowerCase()) || 
                      v.code.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  /// Tải danh sách phần thưởng mẫu
  Future<void> loadRewards() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    // Đồng thời gọi API lấy Vouchers thật
    try {
      _vouchers = await _vouchersRepository.getVouchers();
      
      // Chuyển đổi Vouchers thật từ API sang RewardEntity để hiển thị đồng bộ ở Tab 1
      _rewards = _vouchers.map((v) {
        return RewardEntity(
          id: v.id,
          title: v.title,
          description: 'Mã giảm giá: ${v.code} - Hạn dùng ${v.expiryDays} ngày kể từ lúc nhận.',
          pointsRequired: v.pointCost,
          stock: v.stockQuantity,
          status: v.isActive ? 'ACTIVE' : 'SUSPENDED',
          expiryDate: v.validTo.split('T')[0],
          imageUrl: 'https://images.unsplash.com/photo-1589758438368-0ad531db3366?w=200&auto=format&fit=crop&q=60',
        );
      }).toList();
    } catch (e) {
      debugPrint('Lỗi loadRewards: $e');
      _vouchers = [];
      _rewards = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  void searchRewards(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// CRUD - Thêm phần thưởng
  Future<void> createReward(String title, String description, int points, int stock, String expiry) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    final newReward = RewardEntity(
      id: 'r-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      description: description,
      pointsRequired: points,
      stock: stock,
      status: stock > 0 ? 'ACTIVE' : 'OUT_OF_STOCK',
      expiryDate: expiry,
      imageUrl: 'https://images.unsplash.com/photo-1589758438368-0ad531db3366?w=200&auto=format&fit=crop&q=60', // Placeholder
    );

    _rewards.insert(0, newReward);
    _isLoading = false;
    notifyListeners();
  }

  /// CRUD - Sửa phần thưởng
  Future<void> updateReward(
    String id, {
    String? title,
    String? description,
    int? pointsRequired,
    int? stock,
    String? status,
    String? expiryDate,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    final index = _rewards.indexWhere((r) => r.id == id);
    if (index != -1) {
      final oldReward = _rewards[index];
      _rewards[index] = oldReward.copyWith(
        title: title,
        description: description,
        pointsRequired: pointsRequired,
        stock: stock,
        status: status ?? (stock != null && stock > 0 ? 'ACTIVE' : 'OUT_OF_STOCK'),
        expiryDate: expiryDate,
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  /// CRUD - Xóa phần thưởng
  Future<void> deleteReward(String id) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    _rewards.removeWhere((r) => r.id == id);
    _isLoading = false;
    notifyListeners();
  }

  /// CRUD - Tạo mới Voucher thông qua API thật
  Future<bool> createVoucher({
    required String code,
    required String title,
    required String discountType,
    required int discountValue,
    required int maxDiscount,
    required int pointCost,
    required int stockQuantity,
    required List<int> applicableTiers,
    required String validFrom,
    required String validTo,
    required int expiryDays,
    required bool isActive,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newVoucher = await _vouchersRepository.createVoucher(
        code: code,
        title: title,
        discountType: discountType,
        discountValue: discountValue,
        maxDiscount: maxDiscount,
        pointCost: pointCost,
        stockQuantity: stockQuantity,
        applicableTiers: applicableTiers,
        validFrom: validFrom,
        validTo: validTo,
        expiryDays: expiryDays,
        isActive: isActive,
      );

      _vouchers.insert(0, newVoucher);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Lỗi tạo voucher: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// CRUD - Cập nhật Voucher thông qua API thật
  Future<bool> updateVoucher(String id, {
    required String code,
    required String title,
    required String discountType,
    required int discountValue,
    required int maxDiscount,
    required int pointCost,
    required int stockQuantity,
    required List<int> applicableTiers,
    required String validFrom,
    required String validTo,
    required int expiryDays,
    required bool isActive,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updatedVoucher = await _vouchersRepository.updateVoucher(
        id,
        code: code,
        title: title,
        discountType: discountType,
        discountValue: discountValue,
        maxDiscount: maxDiscount,
        pointCost: pointCost,
        stockQuantity: stockQuantity,
        applicableTiers: applicableTiers,
        validFrom: validFrom,
        validTo: validTo,
        expiryDays: expiryDays,
        isActive: isActive,
      );

      final index = _vouchers.indexWhere((v) => v.id == id);
      if (index != -1) {
        _vouchers[index] = updatedVoucher;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Lỗi cập nhật voucher: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// CRUD - Vô hiệu hóa Voucher thông qua API thật
  Future<bool> deleteVoucher(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _vouchersRepository.deleteVoucher(id);
      _vouchers.removeWhere((v) => v.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Lỗi vô hiệu hóa voucher: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

// lib/features/rewards/data/repositories/vouchers_repository_impl.dart

import '../../domain/entities/voucher_entity.dart';
import '../datasources/vouchers_remote_data_source.dart';

abstract class VouchersRepository {
  Future<List<VoucherEntity>> getVouchers({int limit = 20, int offset = 0});
  Future<VoucherEntity> getVoucherDetail(String id);
  Future<VoucherEntity> createVoucher({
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
  });
  Future<VoucherEntity> updateVoucher(String id, {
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
  });
  Future<void> deleteVoucher(String id);
}

class VouchersRepositoryImpl implements VouchersRepository {
  final VouchersRemoteDataSource _remoteDataSource;

  VouchersRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<VoucherEntity>> getVouchers({int limit = 20, int offset = 0}) async {
    final responseBody = await _remoteDataSource.getVouchers(limit: limit, offset: offset);
    final dynamic rawData = responseBody['data'] ?? responseBody['results'] ?? responseBody;
    final List<dynamic> listData = rawData is List ? rawData : [];
    return listData.map((json) => VoucherEntity.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<VoucherEntity> createVoucher({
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
    final payload = {
      'code': code,
      'title': title,
      'discount_type': discountType,
      'discount_value': discountValue,
      'max_discount': maxDiscount,
      'point_cost': pointCost,
      'stock_quantity': stockQuantity,
      'applicable_tiers': applicableTiers,
      'valid_from': validFrom,
      'valid_to': validTo,
      'expiry_days': expiryDays,
      'is_active': isActive,
    };

    final responseBody = await _remoteDataSource.createVoucher(payload);
    final map = (responseBody['data'] ?? responseBody) as Map<String, dynamic>;
    return VoucherEntity.fromJson(map);
  }

  @override
  Future<VoucherEntity> getVoucherDetail(String id) async {
    final responseBody = await _remoteDataSource.getVoucherDetail(id);
    final map = (responseBody['data'] ?? responseBody) as Map<String, dynamic>;
    return VoucherEntity.fromJson(map);
  }

  @override
  Future<VoucherEntity> updateVoucher(String id, {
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
    final payload = {
      'code': code,
      'title': title,
      'discount_type': discountType,
      'discount_value': discountValue,
      'max_discount': maxDiscount,
      'point_cost': pointCost,
      'stock_quantity': stockQuantity,
      'applicable_tiers': applicableTiers,
      'valid_from': validFrom,
      'valid_to': validTo,
      'expiry_days': expiryDays,
      'is_active': isActive,
    };

    final int intId = int.tryParse(id) ?? 0;
    final responseBody = await _remoteDataSource.updateVoucher(intId.toString(), payload);
    final map = (responseBody['data'] ?? responseBody) as Map<String, dynamic>;
    return VoucherEntity.fromJson(map);
  }

  @override
  Future<void> deleteVoucher(String id) async {
    final int intId = int.tryParse(id) ?? 0;
    await _remoteDataSource.deleteVoucher(intId.toString());
  }
}

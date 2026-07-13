// lib/features/point_rules/data/repositories/point_configs_repository_impl.dart

import '../../domain/entities/point_rule_entity.dart';
import '../datasources/point_configs_remote_data_source.dart';

abstract class PointConfigsRepository {
  Future<PointRuleEntity> getPointRule();
  Future<void> updatePointRule(PointRuleEntity rule);
  Future<PointRuleEntity> createPointRule(PointRuleEntity rule);
}

class PointConfigsRepositoryImpl implements PointConfigsRepository {
  final PointConfigsRemoteDataSource _remoteDataSource;
  
  // Lưu trữ ID nhận từ server, mặc định thường là 1
  int _configId = 1;

  PointConfigsRepositoryImpl(this._remoteDataSource);

  @override
  Future<PointRuleEntity> getPointRule() async {
    final responseBody = await _remoteDataSource.getPointConfigs();
    final listData = responseBody['data'] as List<dynamic>;
    if (listData.isEmpty) {
      return PointRuleEntity(
        conversionAmount: 10000,
        pointsEarned: 1,
        signUpBonus: 0,
        birthdayBonus: 0,
        maxPointsPerOrder: 0,
        enablePointsExpiry: false,
      );
    }
    
    final item = listData.first as Map<String, dynamic>;
    _configId = int.tryParse(item['id']?.toString() ?? '') ?? 1;
    
    return PointRuleEntity(
      conversionAmount: int.tryParse(item['spend_amount']?.toString() ?? '') ?? 10000,
      pointsEarned: int.tryParse(item['earn_points']?.toString() ?? '') ?? 1,
      signUpBonus: 100, // API hiện tại không lưu, giữ mặc định/tạm thời
      birthdayBonus: 500,
      maxPointsPerOrder: 1000,
      enablePointsExpiry: !(item['is_active'] as bool? ?? true),
    );
  }

  @override
  Future<void> updatePointRule(PointRuleEntity rule) async {
    final payload = {
      'spend_amount': rule.conversionAmount,
      'earn_points': rule.pointsEarned,
      'is_active': !rule.enablePointsExpiry,
    };
    await _remoteDataSource.updatePointConfig(_configId, payload);
  }

  @override
  Future<PointRuleEntity> createPointRule(PointRuleEntity rule) async {
    final payload = {
      'spend_amount': rule.conversionAmount,
      'earn_points': rule.pointsEarned,
      'is_active': !rule.enablePointsExpiry,
    };
    final responseBody = await _remoteDataSource.createPointConfig(payload);
    final map = responseBody['data'] as Map<String, dynamic>;
    _configId = int.tryParse(map['id']?.toString() ?? '') ?? 1;

    return PointRuleEntity(
      conversionAmount: int.tryParse(map['spend_amount']?.toString() ?? '') ?? 10000,
      pointsEarned: int.tryParse(map['earn_points']?.toString() ?? '') ?? 1,
      signUpBonus: 100,
      birthdayBonus: 500,
      maxPointsPerOrder: 1000,
      enablePointsExpiry: !(map['is_active'] as bool? ?? true),
    );
  }
}

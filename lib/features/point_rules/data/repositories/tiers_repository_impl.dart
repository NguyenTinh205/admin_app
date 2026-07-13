// lib/features/point_rules/data/repositories/tiers_repository_impl.dart

import '../../domain/entities/tier_entity.dart';
import '../datasources/tiers_remote_data_source.dart';

abstract class TiersRepository {
  Future<List<TierEntity>> getTiers();
  Future<TierEntity> updateTier(String id, {
    required String tierName,
    required int minPoints,
    required double pointMultiplier,
    required String colorCode,
  });
}

class TiersRepositoryImpl implements TiersRepository {
  final TiersRemoteDataSource _remoteDataSource;

  TiersRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<TierEntity>> getTiers() async {
    final responseBody = await _remoteDataSource.getTiers();
    final listData = responseBody['data'] as List<dynamic>;
    return listData.map((json) => TierEntity.fromJson(json as Map<String, dynamic>)).toList();
  }

  @override
  Future<TierEntity> updateTier(String id, {
    required String tierName,
    required int minPoints,
    required double pointMultiplier,
    required String colorCode,
  }) async {
    final payload = {
      'tier_name': tierName,
      'min_points': minPoints,
      'point_multiplier': pointMultiplier,
      'color_code': colorCode,
    };

    final int intId = int.tryParse(id) ?? 0;
    final responseBody = await _remoteDataSource.updateTier(intId.toString(), payload);
    final map = responseBody['data'] as Map<String, dynamic>;
    return TierEntity.fromJson(map);
  }
}

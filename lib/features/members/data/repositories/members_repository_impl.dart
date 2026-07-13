// lib/features/members/data/repositories/members_repository_impl.dart

import '../../domain/entities/member_entity.dart';
import '../../domain/repositories/members_repository.dart';
import '../datasources/members_remote_data_source.dart';

class MembersRepositoryImpl implements MembersRepository {
  final MembersRemoteDataSource _remoteDataSource;

  MembersRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<MemberEntity>> getCustomers({
    String? search,
    int? tierId,
    String? isActive,
    int page = 1,
    int limit = 10,
  }) async {
    final responseBody = await _remoteDataSource.getCustomers(
      search: search,
      tierId: tierId,
      isActive: isActive,
      page: page,
      limit: limit,
    );
    final dataMap = responseBody['data'] as Map<String, dynamic>? ?? {};
    final list = dataMap['customers'] as List<dynamic>? ?? [];
    return list.map((item) => MemberEntity.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<MemberEntity> getCustomerDetail(String id) async {
    final responseBody = await _remoteDataSource.getCustomerDetail(id);
    final dataMap = responseBody['data'] as Map<String, dynamic>? ?? {};
    return MemberEntity.fromJson(dataMap);
  }

  @override
  Future<void> updateCustomer(String id, Map<String, dynamic> data) async {
    await _remoteDataSource.updateCustomer(id, data);
  }

  @override
  Future<void> deleteCustomer(String id) async {
    await _remoteDataSource.deleteCustomer(id);
  }
}

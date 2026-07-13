// lib/features/members/domain/repositories/members_repository.dart

import '../entities/member_entity.dart';

abstract class MembersRepository {
  Future<List<MemberEntity>> getCustomers({
    String? search,
    int? tierId,
    String? isActive,
    int page = 1,
    int limit = 10,
  });
  Future<MemberEntity> getCustomerDetail(String id);
  Future<void> updateCustomer(String id, Map<String, dynamic> data);
  Future<void> deleteCustomer(String id);
}

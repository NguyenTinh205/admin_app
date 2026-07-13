import 'package:flutter/material.dart';
import '../../domain/entities/point_rule_entity.dart';
import '../../domain/entities/tier_entity.dart';
import '../../data/repositories/point_configs_repository_impl.dart';
import '../../data/repositories/tiers_repository_impl.dart';

class PointRulesController extends ChangeNotifier {
  final PointConfigsRepository _repository;
  final TiersRepository _tiersRepository;
  
  bool _isLoading = false;
  PointRuleEntity? _rule;
  List<TierEntity> _tiers = [];
  bool _isSuccess = false;

  PointRulesController(this._repository, this._tiersRepository);

  bool get isLoading => _isLoading;
  PointRuleEntity? get rule => _rule;
  List<TierEntity> get tiers => _tiers;
  bool get isSuccess => _isSuccess;

  /// Tải quy tắc tích điểm thực tế từ API
  Future<void> loadRules() async {
    _isLoading = true;
    notifyListeners();

    try {
      _rule = await _repository.getPointRule();
    } catch (_) {
      _rule = PointRuleEntity(
        conversionAmount: 10000,
        pointsEarned: 1,
        signUpBonus: 100,
        birthdayBonus: 500,
        maxPointsPerOrder: 1000,
        enablePointsExpiry: false,
      );
    }

    try {
      _tiers = await _tiersRepository.getTiers();
    } catch (_) {
      _tiers = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Cập nhật quy tắc tích điểm qua API
  Future<void> updateRules(PointRuleEntity newRule) async {
    _isLoading = true;
    _isSuccess = false;
    notifyListeners();

    try {
      await _repository.updatePointRule(newRule);
      _rule = newRule;
      _isSuccess = true;
    } catch (_) {
      _isSuccess = false;
    }

    _isLoading = false;
    notifyListeners();

    // Reset trạng thái thành công sau 2 giây
    await Future.delayed(const Duration(seconds: 2));
    _isSuccess = false;
    notifyListeners();
  }

  /// Tạo mới cấu hình tích điểm qua API (POST)
  Future<void> createRules(PointRuleEntity newRule) async {
    _isLoading = true;
    _isSuccess = false;
    notifyListeners();

    try {
      final created = await _repository.createPointRule(newRule);
      _rule = created;
      _isSuccess = true;
    } catch (_) {
      _isSuccess = false;
    }

    _isLoading = false;
    notifyListeners();

    // Reset trạng thái thành công sau 2 giây
    await Future.delayed(const Duration(seconds: 2));
    _isSuccess = false;
    notifyListeners();
  }

  /// Cập nhật hạng thành viên qua API (PUT)
  Future<bool> updateTier(String id, {
    required String tierName,
    required int minPoints,
    required double pointMultiplier,
    required String colorCode,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updated = await _tiersRepository.updateTier(
        id,
        tierName: tierName,
        minPoints: minPoints,
        pointMultiplier: pointMultiplier,
        colorCode: colorCode,
      );

      final index = _tiers.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tiers[index] = updated;
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

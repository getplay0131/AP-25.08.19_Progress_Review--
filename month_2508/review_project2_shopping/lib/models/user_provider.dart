// ============================================================================
// File: models/user_provider.dart
// 역할(Role): 사용자 프로필 상태 전역 관리 (등급/할인/배송비 계산, 프로필 수정)
// 중요도(Importance): ★★★★☆ (주문 시 할인율/배송비 산정 및 등급 시스템 핵심)
// 흐름(Flow): load 초기화 -> updateProfile/addSpent -> 등급 재계산 -> save+notify
// 설계 메모:
//   - UserProfile 객체 래핑하여 상태 관리 단순화
//   - 구매 완료 시 addSpent로 누적 금액 증가 -> 자동 등급 승급
//   - SharedPreferences 영속화로 앱 재시작 시 프로필 복원
// ============================================================================
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/models/user_profile.dart';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';

class UserProvider extends ChangeNotifier {
  // ========================================================================
  // 내부 상태: UserProfile 객체 래핑
  // ========================================================================
  UserProfile _profile = UserProfile(); // 기본 빈 프로필로 시작
  bool _isLoaded = false; // 초기 로드 완료 여부

  // ========================================================================
  // 외부 접근용 Getter (불변 접근)
  // ========================================================================
  UserProfile get profile => _profile;
  bool get isLoaded => _isLoaded;

  // ========================================================================
  // 초기 로드: SharedPreferences에서 프로필 복원
  // main.dart에서 앱 시작 시 호출
  // ========================================================================
  Future<void> load() async {
    if (_isLoaded) return; // 중복 로드 방지

    try {
      final jsonStr = await SharedPrefsUtil.loadString('user_profile');
      if (jsonStr != null) {
        _profile = UserProfile.fromJsonString(jsonStr);
      }
    } catch (e) {
      // 로드 실패 시 기본 프로필 유지 (앱 크래시 방지)
      _profile = UserProfile();
    }

    _isLoaded = true;
    notifyListeners();
  }

  // ========================================================================
  // 프로필 정보 업데이트 (이름, 전화번호, 주소)
  // OrderScreen에서 결제 전 프로필 입력/수정 시 호출
  // ========================================================================
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? address,
  }) async {
    _profile.updateProfile(newName: name, newPhone: phone, newAddress: address);
    await _save();
    notifyListeners();
  }

  // ========================================================================
  // 구매 금액 누적 추가 (등급 승급 트리거)
  // OrderScreen에서 결제 완료 후 호출
  // ========================================================================
  Future<void> addSpent(int amount) async {
    if (amount <= 0) return; // 양수만 허용

    final previousTier = _profile.tier; // 기존 등급 저장
    _profile.addSpent(amount); // 누적 금액 증가

    await _save();
    notifyListeners();

    // 등급 승급 알림 (향후 SnackBar 등으로 확장 가능)
    if (_profile.tier != previousTier) {
      debugPrint('등급 승급: ${previousTier.name} -> ${_profile.tier.name}');
    }
  }

  // ========================================================================
  // 내부 저장 메서드: JSON 직렬화 후 SharedPreferences에 영속화
  // ========================================================================
  Future<void> _save() async {
    try {
      await SharedPrefsUtil.saveString('user_profile', _profile.toJsonString());
    } catch (e) {
      debugPrint('UserProfile 저장 실패: $e');
      // 저장 실패해도 메모리 상태는 유지 (일시적 오류 대응)
    }
  }

  // ========================================================================
  // 개발/테스트용: 프로필 초기화
  // ========================================================================
  Future<void> clearProfile() async {
    _profile = UserProfile();
    await _save();
    notifyListeners();
  }

  // ========================================================================
  // 디버깅용: 현재 프로필 상태 출력
  // ========================================================================
  void debugPrintProfile() {
    debugPrint('''
UserProfile 상태:
- 이름: ${_profile.name ?? '미입력'}
- 전화번호: ${_profile.phone ?? '미입력'}
- 주소: ${_profile.address ?? '미입력'}
- 누적 구매금액: ₩${_profile.totalSpent}
- 등급: ${_profile.tier.name}
- 할인율: ${(_profile.discountRate * 100).toStringAsFixed(1)}%
- 배송비: ₩${_profile.shippingFee}
- 프로필 완성: ${_profile.isComplete}
    ''');
  }
}

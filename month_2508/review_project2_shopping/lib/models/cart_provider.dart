// ============================================================================
// File: models/cart_provider.dart
// 역할(Role): 장바구니 상태 전역 관리 (아이템 CRUD, 수량 조정, 총액 계산, 영속화)
// 중요도(Importance): ★★★★☆ (주문 생성의 입력 원천 / 다수 화면 공유 상태)
// 흐름(Flow): 생성자 -> 로컬로드(reloadCart) -> find/add/update/remove -> save+notify
// 설계 메모:
//   - 내부 리스트 _cartItems 직접 노출 방지 (불변 List 반환)
//   - notifyListeners()를 즉시 호출하여 UI 반응성 최적화
//   - SharedPreferences 직렬화 단순 JSON (성능/충돌 단순 요구)
//   - 초기 장바구니 새로고침 문제 해결: 상태 변경 시 즉시 UI 업데이트
// ============================================================================
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/models/cart_item.dart'; // 수정된 import 경로
import 'dart:convert';
import 'package:review_project2_shopping/utils/shared_prefs_util.dart';

class CartProvider extends ChangeNotifier {
  // ========================================================================
  // 생성자: 의존성 주입 및 초기 로드
  // main.dart에서 Provider 생성 시 호출되어 기존 장바구니 데이터 복원
  // ========================================================================
  CartProvider({required this.object}) {
    reloadCart(); // 최초 구동 시 저장된 장바구니 로드
  }

  // ========================================================================
  // 내부 상태 필드
  // ========================================================================
  final dynamic object; // (예약 필드) 확장/DI 목적 - 현재 비즈니스 로직 비의존
  List<CartItem> _cartItems = []; // 내부 보관 리스트 (직접 수정 차단)
  bool _isLoading = false; // 비동기 로드 상태 표시 (스켈레톤/UI 구분용) - 초기값 false로 변경

  // ========================================================================
  // 조회 유틸: 상품 ID로 CartItem 탐색 (없으면 null)
  // 중복 추가 방지 및 수량 조절 시 기존 아이템 찾기에 사용
  // ========================================================================
  CartItem? findItem(String productId) {
    try {
      return _cartItems.firstWhere((e) => e.productId == productId);
    } catch (_) {
      return null; // 찾지 못한 경우 null 반환 (안전 처리)
    }
  }

  // ========================================================================
  // 추가: 존재 시 수량 증가 / 미존재 시 신규 삽입
  // ProductContentScreen에서 "장바구니에 추가" 버튼 클릭 시 호출
  // 즉시 UI 반영을 위해 notifyListeners() 먼저 호출 후 저장
  // ========================================================================
  void addItem(CartItem item) {
    final existing = findItem(item.productId);
    if (existing != null) {
      existing.increment(); // 기존 아이템의 수량만 증가
    } else {
      _cartItems.add(item); // 새로운 아이템 추가
    }
    // 즉시 UI 업데이트를 위해 notifyListeners()를 먼저 호출
    notifyListeners();
    _saveCart(); // 비동기 저장은 백그라운드에서
  }

  // ========================================================================
  // 증감 편의 메서드 (UI에서 수량 연산 로직 제거 -> 단순 호출)
  // CartScreen에서 +/- 버튼 클릭 시 사용
  // ========================================================================
  void incrementQuantity(String productId) {
    final item = findItem(productId);
    if (item == null) return; // 아이템이 없으면 무시

    item.increment(); // CartItem의 수량 증가 메서드 활용
    notifyListeners(); // 즉시 UI 업데이트
    _saveCart(); // 백그라운드 저장
  }

  void decrementQuantity(String productId) {
    final item = findItem(productId);
    if (item == null) return;

    if (item.quantity > 1) {
      item.decrement(); // 수량 감소
      notifyListeners();
      _saveCart();
    } else {
      removeItem(productId); // 1 -> 0 은 제거로 해석
    }
  }

  // ========================================================================
  // 제거: ID 매칭 아이템 삭제
  // CartScreen에서 삭제 버튼 클릭 시 호출
  // ========================================================================
  void removeItem(String productId) {
    _cartItems.removeWhere((cartItem) => cartItem.productId == productId);
    notifyListeners(); // 즉시 UI 업데이트
    _saveCart(); // 백그라운드 저장
  }

  // ========================================================================
  // 직접 수량 설정 (0 이하 -> 제거)
  // 향후 수량 직접 입력 기능 구현 시 활용 가능
  // ========================================================================
  void updateItemQuantity(String productId, int quantity) {
    final item = findItem(productId);
    if (item == null) return;

    if (quantity > 0) {
      item.quantity = quantity; // 양수면 수량 설정
      notifyListeners();
      _saveCart();
    } else {
      removeItem(productId); // 0 이하면 아이템 제거
    }
  }

  // ========================================================================
  // 주문 완료 등 전체 초기화
  // OrderScreen에서 결제 완료 후 장바구니 비우기에 사용
  // ========================================================================
  void clearCart() {
    _cartItems.clear(); // 모든 아이템 제거
    notifyListeners(); // 즉시 UI 업데이트
    _saveCart(); // 백그라운드 저장
  }

  // ========================================================================
  // 파생 상태 (외부 제공용 Getter) - 계산된 값들
  // UI에서 장바구니 상태 표시에 사용
  // ========================================================================
  List<CartItem> get cartItems =>
      List.unmodifiable(_cartItems); // 불변 뷰 (외부 수정 차단)
  int get totalAmount =>
      _cartItems.fold(0, (t, i) => t + i.totalPrice); // 총 금액 계산
  int get itemCount => _cartItems.length; // 아이템 종류 수 (배지 표시용)
  bool containsItem(String productId) => // 포함 여부 확인
      _cartItems.any((cartItem) => cartItem.productId == productId);
  bool isInCart(String productId) => containsItem(productId); // 별칭 (가독성)
  bool get isLoading => _isLoading; // 로딩 상태 (Shimmer 표시 판단용)

  // ========================================================================
  // 직렬화 저장: JSON 형태로 SharedPreferences에 영속화
  // 앱 재시작 시에도 장바구니 내용 유지
  // 비동기 처리로 UI 블로킹 방지
  // ========================================================================
  Future<void> _saveCart() async {
    try {
      final cartJson = jsonEncode(_cartItems.map((e) => e.toJson()).toList());
      await SharedPrefsUtil.saveString('cart_items', cartJson);
    } catch (e) {
      // 저장 실패해도 메모리 상태는 유지 (일시적 오류 대응)
      debugPrint('Cart 저장 실패: $e');
    }
  }

  // ========================================================================
  // 역직렬화 로드: SharedPreferences에서 장바구니 복원
  // 예외 발생 시 빈 배열로 대체하여 앱 크래시 방지
  // 로딩 상태 최소화로 초기 UI 반응성 개선
  // ========================================================================
  Future<void> _loadCart() async {
    try {
      final cartJson = await SharedPrefsUtil.loadString('cart_items');
      final decoded = SharedPrefsUtil.decodeJson(cartJson);

      if (decoded is List) {
        try {
          _cartItems = decoded.map((e) => CartItem.fromJson(e)).toList();
        } catch (_) {
          _cartItems = []; // 파싱 실패 시 빈 장바구니
        }
      } else {
        _cartItems = []; // 잘못된 데이터 형식 시 빈 장바구니
      }
    } catch (e) {
      _cartItems = []; // 로드 실패 시 빈 장바구니
      debugPrint('Cart 로드 실패: $e');
    }

    // 로딩 완료 후 즉시 UI 업데이트
    notifyListeners();
  }

  // ========================================================================
  // 외부 강제 리로드 API
  // 개발/디버깅 시 장바구니 상태 강제 새로고침
  // ========================================================================
  Future<void> reloadCart() async => _loadCart();
}

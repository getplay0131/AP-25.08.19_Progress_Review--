// ============================================================================
// File: models/cartItem.dart
// 역할(Role): 장바구니에 담긴 개별 상품 스냅샷 표현 (수량/가격 합 계산, 증감 로직)
// 중요도(Importance): ★★★★☆ (OrderItem 변환 및 CartProvider 핵심 구성 단위)
// 흐름(Flow): 필드 정의 -> fromProduct 변환 팩토리 -> 수량 및 계산 로직 -> JSON 직렬화/역직렬화
// 설계 메모:
//   - product 원본과 분리된 스냅샷 (가격/이름 변경 시 장바구니 내부 일관성 유지)
//   - 수량 증감 메서드에서 최소값(1) 보장 -> UI 레벨에서 검증 단순화
// ============================================================================
import 'package:review_project2_shopping/models/product.dart';

class CartItem {
  // ========================================================================
  // 필드: 장바구니 표시 및 가격 계산에 필요한 최소 정보 집약
  // ========================================================================
  final String productId; // 원본 product 식별자 (중복 체크 및 수량 조절 키)
  final String productName; // 표시용 상품명 (스냅샷 - 원본 변경과 독립)
  final int price; // 단가 (담을 당시 가격 고정 - 가격 변동과 무관)
  int quantity; // 선택 수량 (변경 가능한 유일한 필드)
  final String? imageUrl; // 대표 이미지 (UI 표시용)
  final String? description; // 간단 설명 (상품 구별용)
  final category categoryType; // 카테고리 (필터/표시용)

  // ========================================================================
  // 생성자: 모든 필수 필드 받아서 불변 스냅샷 생성
  // ========================================================================
  CartItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.categoryType,
    this.imageUrl, // 선택 필드 (없어도 동작)
    this.description, // 선택 필드 (없어도 동작)
  });

  // ========================================================================
  // Factory: product -> CartItem 변환 (필수 속성 복사 / 수량 기본 1)
  // ProductContentScreen에서 "장바구니에 추가" 시 사용
  // ========================================================================
  factory CartItem.fromProduct(product p, {int quantity = 1}) => CartItem(
    productId: p.getProductId, // 안전한 getter 사용
    productName: p.getProductName, // 상품명 스냅샷
    price: p.getPrice, // 가격 스냅샷 (할인 전 원가)
    quantity: quantity, // 초기 수량 (기본 1개)
    categoryType: p.getCategoryType, // 카테고리 정보
    imageUrl: p.getImageUrl, // 이미지 URL 복사
    description: p.getDescription, // 설명 복사
  );

  // ========================================================================
  // 계산 속성: 라인 총액 (단가 * 수량)
  // CartScreen 및 OrderScreen에서 금액 표시에 사용
  // ========================================================================
  int get totalPrice => price * quantity;

  // ========================================================================
  // 수량 증감 메서드: UI 버튼 클릭 시 호출
  // CartProvider에서 delegated 호출되어 실제 수량 변경 수행
  // ========================================================================
  void increment() => quantity += 1; // 상한 없음 (재고 체크는 상위 레이어에서 검증)

  void decrement() {
    if (quantity > 1) quantity -= 1; // 최소 1 유지 (0이 되면 UI에서 제거 처리)
  }

  // ========================================================================
  // JSON 직렬화/역직렬화: 로컬 영속(SharedPreferences) 저장 목적
  // CartProvider에서 앱 재시작 시 장바구니 복원에 사용
  // ========================================================================
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'quantity': quantity,
    'imageUrl': imageUrl,
    'description': description,
    'categoryType': categoryType.index, // enum을 숫자로 저장
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: json['productId'],
    productName: json['productName'],
    price: json['price'],
    quantity: json['quantity'],
    imageUrl: json['imageUrl'],
    description: json['description'],
    categoryType: category.values[json['categoryType']], // 숫자를 enum으로 복원
  );
}

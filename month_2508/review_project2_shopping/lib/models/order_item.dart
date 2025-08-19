// ============================================================================
// File: models/order_item.dart
// 역할(Role): 주문 확정 시 장바구니 CartItem 을 스냅샷으로 고정한 라인 아이템
// 중요도(Importance): ★★★★☆ (주문 금액 계산/주문 내역 표시 기본 단위)
// 흐름(Flow): CartItem 변환 -> 불변 필드 보관 -> lineTotal 계산 -> JSON 직렬화/역직렬화
// 설계 메모:
//   - quantity/price 등 주문 시점 값 고정 (추후 상품 가격 변경 영향 차단)
//   - categoryType 으로 주문 내역 카테고리 필터/통계 확장 가능
// ============================================================================
import 'package:review_project2_shopping/models/cart_item.dart'; // 수정된 import 경로
import 'package:review_project2_shopping/models/product.dart';

class OrderItem {
  // ========================================================================
  // 고정 스냅샷 필드: 주문 시점 데이터 영구 보존
  // 향후 상품 정보 변경과 무관하게 주문 당시 정보 유지
  // ========================================================================
  final String productId; // 상품 ID (추적/참조용)
  final String productName; // 주문 당시 상품명 (고정)
  final int price; // 단가 (주문 시점 가격 스냅샷)
  final int quantity; // 수량 (주문 후 변경 불가)
  final category categoryType; // 카테고리 (통계/필터링용)
  final String? imageUrl; // 이미지 URL (선택적)

  // ========================================================================
  // 생성자: 모든 필수 데이터 받아서 불변 객체 생성
  // ========================================================================
  const OrderItem({
    required this.productId,
    required this.productName,
    required this.price,
    required this.quantity,
    required this.categoryType,
    this.imageUrl,
  });

  // ========================================================================
  // Factory 메서드: 장바구니 아이템 -> 주문 아이템 변환 (스냅샷 고정)
  // CartScreen에서 "주문하기" 버튼 클릭 시 호출
  // 주문 생성 시점의 장바구니 상태를 영구적으로 기록
  // ========================================================================
  factory OrderItem.fromCartItem(CartItem c) => OrderItem(
    productId: c.productId,
    productName: c.productName,
    price: c.price, // 장바구니 담을 당시 가격 유지
    quantity: c.quantity, // 주문 시점 수량 고정
    categoryType: c.categoryType,
    imageUrl: c.imageUrl,
  );

  // ========================================================================
  // 계산 속성: 라인 단위 총액 (단가 × 수량)
  // OrderScreen과 OrderHistoryScreen에서 금액 표시에 사용
  // ========================================================================
  int get lineTotal => price * quantity;

  // ========================================================================
  // JSON 직렬화/역직렬화: 주문 내역 영속 저장용
  // OrderProvider에서 SharedPreferences 저장/로드에 사용
  // ========================================================================
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'quantity': quantity,
    'categoryType': categoryType.index, // enum을 숫자로 저장
    'imageUrl': imageUrl,
  };

  // JSON에서 OrderItem 객체 복원
  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'],
    productName: json['productName'],
    price: json['price'],
    quantity: json['quantity'],
    categoryType: category.values[json['categoryType']], // 숫자를 enum으로 복원
    imageUrl: json['imageUrl'],
  );
}

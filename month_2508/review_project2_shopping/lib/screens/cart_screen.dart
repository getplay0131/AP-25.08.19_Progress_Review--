// ============================================================================
// File: screens/cart_screen.dart
// 역할(Role): 장바구니 아이템 목록 표시 / 수량 증감 / 상품 제거 / 주문 화면 이동
// 중요도(Importance): ★★★★☆ (구매 전 단계 핵심 UI, OrderScreen 진입 경로)
// 흐름(Flow): Provider(cart) 구독 -> ListView 아이템 렌더 -> bottomBar 요약/주문 버튼
// 설계 메모:
//   - 상태 변경은 CartProvider 메서드 호출 (setState 최소화)
//   - OrderItem 변환은 주문 버튼 클릭 시 1회 스냅샷 생성
//   - 이미지를 수량 버튼 앞에 배치하여 구매 유도 효과 증대
//   - AppTheme 기반 일관된 디자인 시스템 적용
//   - 로딩 상태 및 에러 상태 UI 개선
// ============================================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/models/cart_item.dart';
import 'package:review_project2_shopping/models/order_item.dart';
import 'package:review_project2_shopping/utils/app_theme.dart';
import 'package:shimmer/shimmer.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  _CartScreenState createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // ========================================================================
  // Shimmer 효과를 위한 로딩 상태 시뮬레이션 (과도하지 않게 3개만)
  // ========================================================================
  Widget _buildShimmerItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.symmetric(
          vertical: AppTheme.spacingS,
          horizontal: AppTheme.spacingM,
        ),
        decoration: AppTheme.cardDecoration,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 16,
                      color: Colors.white,
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    Container(width: 100, height: 12, color: Colors.white),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('장바구니', style: AppTheme.headingSmall),
        backgroundColor: AppTheme.surfaceColor,
        elevation: AppTheme.elevationLow,
        iconTheme: IconThemeData(color: AppTheme.textPrimaryColor),
      ),
      body: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          final cartItems = cartProvider.cartItems;

          // 로딩 상태일 때 Shimmer 효과 표시 (과도하지 않게 3개만)
          if (cartProvider.isLoading) {
            return Column(
              children: List.generate(3, (index) => _buildShimmerItem()),
            );
          }

          // 빈 장바구니 상태
          if (cartItems.isEmpty) {
            return AppWidgets.emptyState(
              icon: Icons.shopping_cart_outlined,
              title: '장바구니가 비어 있습니다',
              message: '상품을 둘러보고 장바구니에 담아보세요!',
              onAction: () => Navigator.pop(context),
              actionButtonText: '쇼핑 계속하기',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            itemCount: cartItems.length,
            itemBuilder: (context, index) {
              final CartItem item = cartItems[index];
              return Container(
                margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                decoration: AppTheme.cardDecorationElevated,
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  child: Row(
                    children: [
                      // 상품 이미지 (수량 버튼 앞에 배치로 구매 유도)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppTheme.backgroundColor,
                          ),
                          child: item.imageUrl?.isNotEmpty == true
                              ? Image.asset(
                                  item.imageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      color: AppTheme.backgroundColor,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.image_not_supported,
                                            color: AppTheme.textHintColor,
                                            size: 32,
                                          ),
                                          const SizedBox(
                                            height: AppTheme.spacingXS,
                                          ),
                                          Text(
                                            '이미지 로드 실패',
                                            style: AppTheme.caption,
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.image,
                                      color: AppTheme.textHintColor,
                                      size: 32,
                                    ),
                                    const SizedBox(height: AppTheme.spacingXS),
                                    Text(
                                      '상품 업로드 중...',
                                      style: AppTheme.caption,
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingM),
                      // 상품 정보
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.productName,
                              style: AppTheme.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimaryColor,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppTheme.spacingS),
                            Text(
                              '단가: ₩${item.price}',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                            const SizedBox(height: AppTheme.spacingXS),
                            Text(
                              '총액: ₩${item.totalPrice}',
                              style: AppTheme.bodyLarge.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppTheme.successColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppTheme.spacingM),
                      // 수량 조절 버튼
                      Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusM,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(
                                    Icons.remove,
                                    size: 20,
                                    color: AppTheme.textSecondaryColor,
                                  ),
                                  onPressed: () => cartProvider
                                      .decrementQuantity(item.productId),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppTheme.spacingM,
                                    vertical: AppTheme.spacingS,
                                  ),
                                  child: Text(
                                    '${item.quantity}',
                                    style: AppTheme.bodyLarge.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.add,
                                    size: 20,
                                    color: AppTheme.primaryColor,
                                  ),
                                  onPressed: () => cartProvider
                                      .incrementQuantity(item.productId),
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingS),
                          // 삭제 버튼
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () {
                              _showDeleteConfirmDialog(
                                context,
                                cartProvider,
                                item,
                              );
                            },
                            style: IconButton.styleFrom(
                              backgroundColor: AppTheme.errorColor.withOpacity(
                                0.1,
                              ),
                              foregroundColor: AppTheme.errorColor,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      // 하단 요약 및 주문 버튼
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          final cartItems = cartProvider.cartItems;

          if (cartItems.isEmpty) return const SizedBox.shrink();

          return Container(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            decoration: BoxDecoration(
              color: AppTheme.surfaceColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 2,
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '총 상품',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondaryColor,
                          ),
                        ),
                        Text(
                          '${cartProvider.itemCount}개',
                          style: AppTheme.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '총 금액',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondaryColor,
                          ),
                        ),
                        Text(
                          '₩${cartProvider.totalAmount}',
                          style: AppTheme.headingSmall.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingM),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final orderItems = cartItems
                          .map((c) => OrderItem.fromCartItem(c))
                          .toList();
                      Navigator.pushNamed(
                        context,
                        '/order',
                        arguments: {
                          'items': orderItems,
                          'total': cartProvider.totalAmount,
                        },
                      );
                    },
                    style: AppTheme.primaryButtonStyle.copyWith(
                      padding: WidgetStateProperty.all(
                        // MaterialStateProperty → WidgetStateProperty 수정
                        const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                      ),
                    ),
                    child: Text(
                      '주문하기',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ========================================================================
  // 삭제 확인 다이얼로그 (개선된 디자인)
  // ========================================================================
  void _showDeleteConfirmDialog(
    BuildContext context,
    CartProvider cartProvider,
    CartItem item,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('상품 삭제', style: AppTheme.headingSmall),
        content: Text('이 상품을 장바구니에서 삭제하시겠습니까?', style: AppTheme.bodyMedium),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              '취소',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondaryColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              cartProvider.removeItem(item.productId);
              Navigator.of(ctx).pop();
              // 삭제 완료 피드백
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('상품이 삭제되었습니다.'),
                  backgroundColor: AppTheme.successColor,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                ),
              );
            },
            child: Text(
              '삭제',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.errorColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

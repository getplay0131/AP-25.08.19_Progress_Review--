// ============================================================================
// File: screens/product_content_screen.dart
// 역할(Role): 단일 상품 상세 정보 표시 + 장바구니 추가 기능 제공
// 중요도(Importance): ★★★★☆ (상품 탐색 → 구매 전환 유도 지점)
// 흐름(Flow): arguments 로 상품 수신 -> UI 렌더 -> 장바구니 상태(Consumer)로 배지/버튼 동기화
// 설계 메모:
//   - 장바구니 추가 시 이미 존재하면 재추가 차단 (중복 방지)
//   - CartItem.fromProduct 이용해 스냅샷 생성 (원본 product 변경 영향 최소화)
//   - 컬럼 레이아웃: 상품정보(상단) -> 이미지(중간 전체 공간 활용) -> 장바구니버튼(하단)
//   - AppTheme 기반 일관된 디자인 시스템 적용
//   - 이미지 크기 문제 해결로 전체 공간 활용
// ============================================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/product.dart';
import 'package:review_project2_shopping/models/cart_item.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/utils/app_theme.dart';

class ProductContentScreen extends StatelessWidget {
  const ProductContentScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // ------------------ Arguments 파싱 ------------------
    final args = ModalRoute.of(context)?.settings.arguments as Map?;
    final product? item = args?['product'] as product?; // 전달된 상품

    if (item == null) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: AppWidgets.errorWidget(
          message: '상품 정보를 불러올 수 없습니다.',
          onRetry: () => Navigator.pop(context),
          retryButtonText: '돌아가기',
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('상품 상세', style: AppTheme.headingSmall),
        backgroundColor: AppTheme.surfaceColor,
        elevation: AppTheme.elevationLow,
        iconTheme: IconThemeData(color: AppTheme.textPrimaryColor),
        actions: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingS),
            child: Consumer<CartProvider>(
              builder: (context, cart, child) {
                return Badge(
                  label: Text("${cart.itemCount}"),
                  backgroundColor: AppTheme.errorColor,
                  child: IconButton(
                    icon: Icon(
                      Icons.shopping_cart_outlined,
                      color: AppTheme.textPrimaryColor,
                    ),
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ------------------ 상품 정보 영역 (상단) ------------------
          Container(
            margin: const EdgeInsets.all(AppTheme.spacingM),
            padding: const EdgeInsets.all(AppTheme.spacingL),
            decoration: AppTheme.cardDecorationElevated,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.getProductName,
                        style: AppTheme.headingMedium.copyWith(
                          color: AppTheme.textPrimaryColor,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.spacingM,
                        vertical: AppTheme.spacingS,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                      ),
                      child: Text(
                        item.getCategoryType.name,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingM),
                Text(
                  item.getDescription,
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textSecondaryColor,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingL),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '가격',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondaryColor,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingXS),
                        Text(
                          '₩${item.getPrice}',
                          style: AppTheme.headingMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.successColor,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '재고',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondaryColor,
                          ),
                        ),
                        const SizedBox(height: AppTheme.spacingXS),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingM,
                            vertical: AppTheme.spacingS,
                          ),
                          decoration: BoxDecoration(
                            color: item.getStock > 10
                                ? AppTheme.successColor.withOpacity(0.1)
                                : AppTheme.warningColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusM,
                            ),
                          ),
                          child: Text(
                            '${item.getStock}개',
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                              color: item.getStock > 10
                                  ? AppTheme.successColor
                                  : AppTheme.warningColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          // ------------------ 상품 이미지 영역 (중간, 전체 공간 활용) ------------------
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
              decoration: AppTheme.cardDecorationElevated,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.radiusL),
                child: item.getImageUrl.isNotEmpty
                    ? Image.asset(
                        item.getImageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: AppTheme.backgroundColor,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.image_not_supported,
                                    size: 80,
                                    color: AppTheme.textHintColor,
                                  ),
                                  const SizedBox(height: AppTheme.spacingM),
                                  Text(
                                    '이미지 로드 실패',
                                    style: AppTheme.bodyLarge.copyWith(
                                      color: AppTheme.textSecondaryColor,
                                    ),
                                  ),
                                  const SizedBox(height: AppTheme.spacingS),
                                  Text(
                                    '네트워크 연결을 확인해주세요',
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.textHintColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        color: AppTheme.backgroundColor,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image,
                                size: 80,
                                color: AppTheme.textHintColor,
                              ),
                              const SizedBox(height: AppTheme.spacingM),
                              Text(
                                '상품 업로드 중...',
                                style: AppTheme.bodyLarge.copyWith(
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ),
                              const SizedBox(height: AppTheme.spacingS),
                              Text(
                                '잠시만 기다려주세요',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.textHintColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),
        ],
      ),
      // ------------------ 장바구니 버튼 (하단 고정) ------------------
      bottomNavigationBar: Container(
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
        child: Consumer<CartProvider>(
          builder: (context, cartProvider, _) {
            final inCart = cartProvider.isInCart(item.getProductId);
            final isOutOfStock = item.getStock <= 0;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 상태 정보 표시
                if (inCart || isOutOfStock)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTheme.spacingS,
                    ),
                    margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                    decoration: BoxDecoration(
                      color: inCart
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : AppTheme.errorColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    ),
                    child: Text(
                      inCart ? '✓ 이미 장바구니에 담긴 상품입니다' : '⚠ 품절된 상품입니다',
                      style: AppTheme.bodyMedium.copyWith(
                        color: inCart
                            ? AppTheme.primaryColor
                            : AppTheme.errorColor,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                // 장바구니 추가 버튼
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: (!inCart && !isOutOfStock)
                        ? () {
                            final cartItem = CartItem.fromProduct(
                              item,
                              quantity: 1,
                            );
                            cartProvider.addItem(cartItem);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    Icon(
                                      Icons.check_circle,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: AppTheme.spacingS),
                                    const Expanded(
                                      child: Text('장바구니에 추가되었습니다.'),
                                    ),
                                  ],
                                ),
                                backgroundColor: AppTheme.successColor,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusM,
                                  ),
                                ),
                                action: SnackBarAction(
                                  label: '장바구니 보기',
                                  textColor: Colors.white,
                                  onPressed: () {
                                    Navigator.pushNamed(context, '/cart');
                                  },
                                ),
                              ),
                            );
                          }
                        : null,
                    style: AppTheme.primaryButtonStyle.copyWith(
                      backgroundColor: WidgetStateProperty.all(
                        // MaterialStateProperty → WidgetStateProperty 수정
                        inCart
                            ? AppTheme.textSecondaryColor
                            : isOutOfStock
                            ? AppTheme.errorColor.withValues(
                                alpha: 0.6,
                              ) // withOpacity → withValues 수정
                            : AppTheme.primaryColor,
                      ),
                      padding: WidgetStateProperty.all(
                        // MaterialStateProperty → WidgetStateProperty 수정
                        const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
                      ),
                    ),
                    child: Text(
                      inCart
                          ? '장바구니에 있음'
                          : isOutOfStock
                          ? '품절'
                          : '장바구니에 추가',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

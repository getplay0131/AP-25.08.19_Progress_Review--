// ============================================================================
// File: screens/order_history_screen.dart
// 역할(Role): 사용자 주문 내역 목록 및 각 주문 상세(상품/주소/금액) 확인 화면
// 중요도(Importance): ★★★★☆ (구매 후 이력 확인 / 고객 신뢰 & CS 근거 데이터 제공)
// 흐름(Flow): Provider(OrderProvider) 구독 -> 역순 정렬 주문 리스트 -> ExpansionTile로 상세 확장
// 설계 메모:
//   - 최신 주문 우선 표시 (reversed.toList()로 시간 역순 정렬)
//   - ExpansionTile로 공간 효율적 상세 정보 제공
//   - 금액 계산은 Order 스냅샷 값 사용 (과거 정책 변경 영향 차단)
//   - AppTheme 기반 일관된 디자인 시스템 적용
//   - 향후 확장: 주문 상태 필터, 날짜 범위 필터, 재주문 기능 추가 용이
// ============================================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/order_provider.dart';
import 'package:review_project2_shopping/models/order.dart';
import 'package:review_project2_shopping/utils/app_theme.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key}); // super parameter 적용

  // ========================================================================
  // 주문 상태 한글 변환 헬퍼 (enum -> 사용자 친화적 텍스트)
  // UI 표시를 위한 간단한 매핑 로직
  // ========================================================================
  String _statusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return '결제 대기'; // 주문 생성됨, 결제 미완료
      case OrderStatus.paid:
        return '결제 완료'; // 결제 성공, 배송 준비중
      case OrderStatus.cancelled:
        return '주문 취소'; // 사용자/시스템 취소
    }
  }

  // ========================================================================
  // 상태별 색상 반환 헬퍼
  // ========================================================================
  Color _statusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return AppTheme.warningColor;
      case OrderStatus.paid:
        return AppTheme.successColor;
      case OrderStatus.cancelled:
        return AppTheme.errorColor;
    }
  }

  // ========================================================================
  // 할인 금액 계산 헬퍼 (스냅샷 데이터에서 역산)
  // Order 엔티티에 별도 discountValue 필드가 없어서 계산으로 추출
  // ========================================================================
  int _calculateDiscountAmount(Order order) {
    // 공식: 할인금액 = 상품금액 - (최종금액 - 배송비)
    final beforeShipping = order.finalAmount - order.shippingFee;
    return (order.subtotal - beforeShipping).clamp(0, order.subtotal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      // ========================================================================
      // AppBar: 간단한 타이틀과 뒤로가기 버튼 (새로운 테마 적용)
      // ========================================================================
      appBar: AppBar(
        title: Text('주문 내역', style: AppTheme.headingSmall),
        backgroundColor: AppTheme.surfaceColor,
        elevation: AppTheme.elevationLow,
        iconTheme: IconThemeData(color: AppTheme.textPrimaryColor),
      ),

      // ========================================================================
      // 메인 바디: OrderProvider 구독 -> 주문 목록 표시
      // Consumer로 주문 데이터 변경사항 실시간 반영
      // ========================================================================
      body: Consumer<OrderProvider>(
        builder: (context, orderProvider, _) {
          final orders = orderProvider.orders.reversed.toList(); // 최신순 정렬

          // ================================================================
          // 빈 상태 처리: 주문 내역이 없을 때 안내 메시지 (새로운 테마 적용)
          // ================================================================
          if (orders.isEmpty) {
            return AppWidgets.emptyState(
              icon: Icons.receipt_long_outlined,
              title: '주문 내역이 없습니다',
              message: '상품을 주문하고 내역을 확인해보세요!',
              onAction: () => Navigator.pop(context),
              actionButtonText: '쇼핑하러 가기',
            );
          }

          // ================================================================
          // 주문 목록 표시: ListView.separated로 구분선과 함께 리스트 렌더링
          // ================================================================
          return ListView.separated(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            itemCount: orders.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppTheme.spacingM), // 카드 간격
            itemBuilder: (context, index) {
              final order = orders[index];
              final discountAmount = _calculateDiscountAmount(order);

              // =============================================================
              // 개별 주문 카드: ExpansionTile로 접을 수 있는 상세 정보 (새로운 디자인)
              // =============================================================
              return Container(
                decoration: AppTheme.cardDecorationElevated,
                child: Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingL,
                      vertical: AppTheme.spacingM,
                    ),
                    childrenPadding: const EdgeInsets.all(AppTheme.spacingL),
                    backgroundColor: AppTheme.surfaceColor,
                    collapsedBackgroundColor: AppTheme.surfaceColor,

                    // ========================================================
                    // 주문 요약 정보 (접힌 상태에서 보이는 부분)
                    // ========================================================
                    title: Text(
                      '주문번호: ${order.orderId.substring(order.orderId.length - 8)}',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryColor,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: AppTheme.spacingS),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '주문일: ${order.createdAt.toLocal().toString().split(' ')[0]}',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.textSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingS),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppTheme.spacingM,
                                  vertical: AppTheme.spacingS,
                                ),
                                decoration: BoxDecoration(
                                  color: _statusColor(order.status).withValues(
                                    alpha: 0.1,
                                  ), // withOpacity → withValues 수정
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.radiusXL,
                                  ),
                                ),
                                child: Text(
                                  _statusText(order.status),
                                  style: AppTheme.bodySmall.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: _statusColor(order.status),
                                  ),
                                ),
                              ),
                              Text(
                                '₩${order.finalAmount}',
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.successColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // ========================================================
                    // 주문 상세 정보 (펼친 상태에서 보이는 부분)
                    // ========================================================
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ============================================
                          // 주문 상품 목록 섹션
                          // ============================================
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppTheme.spacingM),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withValues(
                                alpha: 0.05,
                              ), // withOpacity → withValues 수정
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusM,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.shopping_bag_outlined,
                                  color: AppTheme.primaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: AppTheme.spacingS),
                                Text(
                                  '주문 상품',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingM),

                          // 개별 상품 목록 표시
                          ...order.items.map(
                            (item) => Container(
                              margin: const EdgeInsets.only(
                                bottom: AppTheme.spacingS,
                              ),
                              padding: const EdgeInsets.all(AppTheme.spacingM),
                              decoration: BoxDecoration(
                                color: AppTheme.backgroundColor,
                                borderRadius: BorderRadius.circular(
                                  AppTheme.radiusS,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // 상품명 (좌측, 확장 가능)
                                  Expanded(
                                    flex: 3,
                                    child: Text(
                                      item.productName,
                                      style: AppTheme.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  // 수량 (중앙)
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      'x${item.quantity}',
                                      textAlign: TextAlign.center,
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.textSecondaryColor,
                                      ),
                                    ),
                                  ),
                                  // 라인 총액 (우측)
                                  Expanded(
                                    flex: 1,
                                    child: Text(
                                      '₩${item.lineTotal}',
                                      textAlign: TextAlign.right,
                                      style: AppTheme.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.successColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: AppTheme.spacingL),

                          // ============================================
                          // 배송 정보 섹션
                          // ============================================
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppTheme.spacingM),
                            decoration: BoxDecoration(
                              color: AppTheme.secondaryColor.withValues(
                                alpha: 0.05,
                              ), // withOpacity → withValues 수정
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusM,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.local_shipping_outlined,
                                  color: AppTheme.secondaryColor,
                                  size: 20,
                                ),
                                const SizedBox(width: AppTheme.spacingS),
                                Text(
                                  '배송 정보',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.secondaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingM),

                          Container(
                            padding: const EdgeInsets.all(AppTheme.spacingM),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusS,
                              ),
                            ),
                            child: Column(
                              children: [
                                _buildInfoRow('수령인', order.buyerName),
                                _buildInfoRow('연락처', order.buyerPhone),
                                _buildInfoRow('배송지', order.buyerAddress),
                              ],
                            ),
                          ),

                          const SizedBox(height: AppTheme.spacingL),

                          // ============================================
                          // 결제 정보 섹션
                          // ============================================
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppTheme.spacingM),
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor.withValues(
                                alpha: 0.05,
                              ), // withOpacity → withValues 수정
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusM,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.payment_outlined,
                                  color: AppTheme.accentColor,
                                  size: 20,
                                ),
                                const SizedBox(width: AppTheme.spacingS),
                                Text(
                                  '결제 정보',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.accentColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppTheme.spacingM),

                          Container(
                            padding: const EdgeInsets.all(AppTheme.spacingM),
                            decoration: BoxDecoration(
                              color: AppTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(
                                AppTheme.radiusS,
                              ),
                            ),
                            child: Column(
                              children: [
                                // 상품 금액
                                _buildPriceRow('상품 금액', order.subtotal),

                                // 할인 금액 (있는 경우만 표시)
                                if (discountAmount > 0)
                                  _buildPriceRow(
                                    '할인 (${(order.discountRate * 100).toStringAsFixed(0)}%)',
                                    discountAmount,
                                    isDiscount: true,
                                  ),

                                // 배송비
                                _buildPriceRow(
                                  '배송비',
                                  order.shippingFee,
                                  isShipping: true,
                                ),

                                const SizedBox(height: AppTheme.spacingS),
                                Divider(color: AppTheme.dividerColor),
                                const SizedBox(height: AppTheme.spacingS),

                                // 최종 결제 금액 (강조)
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '최종 결제 금액',
                                      style: AppTheme.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '₩${order.finalAmount}',
                                      style: AppTheme.headingSmall.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.successColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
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
    );
  }

  // ========================================================================
  // 정보 행 빌더 헬퍼 위젯 (라벨: 값 형태의 일관된 표시)
  // 배송 정보 섹션에서 재사용되는 UI 패턴
  // ========================================================================
  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingXS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Text(
              '$label:',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // ========================================================================
  // 가격 행 빌더 헬퍼 위젯
  // ========================================================================
  Widget _buildPriceRow(
    String label,
    int amount, {
    bool isDiscount = false,
    bool isShipping = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingXS),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTheme.bodyMedium.copyWith(
              color: isDiscount
                  ? AppTheme.errorColor
                  : AppTheme.textSecondaryColor,
            ),
          ),
          Text(
            isShipping && amount == 0
                ? '무료배송'
                : '${isDiscount ? '-' : ''}₩$amount',
            style: AppTheme.bodyMedium.copyWith(
              color: isDiscount
                  ? AppTheme.errorColor
                  : AppTheme.textPrimaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

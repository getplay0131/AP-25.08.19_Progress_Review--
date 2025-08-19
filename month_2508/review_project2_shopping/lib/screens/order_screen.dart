// ============================================================================
// File: screens/order_screen.dart
// 역할(Role): 주문 생성 & 결제 화면 (프로필 검증/입력, 할인·배송비 계산, 최종 결제 처리)
// 중요도(Importance): ★★★★★ (Cart -> Order 전환 핵심 UI, UserProfile/OrderProvider 연계)
// 흐름(Flow): arguments 수신(didChangeDependencies) -> 프로필 상태 확인 -> 금액 재계산 -> 결제(_submit)
// 설계 메모:
//   - 프로필 미완성 시 입력 폼 노출 / 완료 시 수정 모드 전환
//   - Order.calculate 로 중복 금액 계산 방지
//   - 결제 후: OrderProvider 저장 -> UserProvider 누적금액 증가 -> Cart 비우기 -> 다이얼로그 -> 홈 이동
// ============================================================================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/order_item.dart';
import 'package:review_project2_shopping/models/order.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/models/order_provider.dart';
import 'package:review_project2_shopping/models/user_provider.dart';
import 'package:review_project2_shopping/models/user_profile.dart';
import 'package:review_project2_shopping/utils/app_theme.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({Key? key}) : super(key: key);

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  // ------------------------------ Form Controllers -------------------------
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  // ------------------------------ Data State -------------------------------
  List<OrderItem> _items = []; // 주문 대상 아이템 스냅샷
  int _subtotal = 0; // 상품 합계
  int _discountValue = 0; // 할인 금액
  int _shippingFee = 0; // 배송비
  int _finalAmount = 0; // 최종 결제 금액
  bool _editProfile = false; // 프로필 수정 모드 여부
  bool _isProcessing = false; // 결제 처리 중복 방지

  // ------------------------------ Lifecycle -------------------------------
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_items.isEmpty) {
      // 최초 1회 arguments 파싱
      final args = ModalRoute.of(context)?.settings.arguments as Map?;
      final passedItems = args?['items'];
      if (passedItems is List<OrderItem>) {
        _items = passedItems;
      }
      _recalculate();
    }
  }

  // ------------------------------ Profile Sync ----------------------------
  void _syncFromProfile(UserProfile profile) {
    _nameCtrl.text = profile.name ?? '';
    _phoneCtrl.text = profile.phone ?? '';
    _addressCtrl.text = profile.address ?? '';
  }

  // ------------------------------ Price Calculation -----------------------
  // 기존 구현된 Order.calculate 메서드를 재사용하여 중복 계산 로직 제거
  void _recalculate() {
    final userProv = Provider.of<UserProvider>(context, listen: false);
    final profile = userProv.profile;

    // Order.calculate 헬퍼 메서드 활용 (중복 계산 로직 제거)
    final calc = Order.calculate(
      items: _items,
      discountRate: profile.discountRate,
      shippingFee: profile.shippingFee,
    );

    setState(() {
      _subtotal = calc['subtotal'];
      _discountValue = calc['discountValue'];
      _shippingFee = profile.shippingFee;
      _finalAmount = calc['finalAmount'];
    });
  }

  // ------------------------------ Submit / Payment ------------------------
  Future<void> _submit() async {
    if (_items.isEmpty || _isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      final userProv = Provider.of<UserProvider>(context, listen: false);
      final profile = userProv.profile;

      // 프로필 입력 필요 / 수정 모드 시 검증 및 저장
      if (!profile.isComplete || _editProfile) {
        if (!_formKey.currentState!.validate()) {
          setState(() => _isProcessing = false);
          return;
        }
        await userProv.updateProfile(
          name: _nameCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          address: _addressCtrl.text.trim(),
        );
      }

      _recalculate();
      final newProfile = userProv.profile;

      final order = Order(
        orderId: DateTime.now().millisecondsSinceEpoch.toString(),
        buyerName: newProfile.name ?? '',
        buyerPhone: newProfile.phone ?? '',
        buyerAddress: newProfile.address ?? '',
        items: _items,
        subtotal: _subtotal,
        discountRate: newProfile.discountRate,
        shippingFee: _shippingFee,
        finalAmount: _finalAmount,
      )..markPaid();

      // 저장 흐름
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      await orderProvider.addOrder(order);
      await userProv.addSpent(_finalAmount);

      // 장바구니 정리
      if (mounted) {
        // mounted 체크 추가
        Provider.of<CartProvider>(context, listen: false).clearCart();
      }

      if (!mounted) return; // async gap 해결

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusL),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: AppTheme.successColor, size: 28),
              const SizedBox(width: AppTheme.spacingS),
              Text(
                '결제 완료',
                style: AppTheme.headingSmall.copyWith(
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '결제되었습니다! 곧 고객님께 인사드릴게요!',
                style: AppTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingM),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(
                    alpha: 0.1,
                  ), // withOpacity → withValues 수정
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: Column(
                  children: [
                    Text(
                      '주문번호',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      order.orderId,
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: AppTheme.primaryButtonStyle,
                child: const Text('확인'),
              ),
            ),
          ],
        ),
      );

      if (!mounted) return; // async gap 해결
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } catch (e) {
      if (mounted) {
        // mounted 체크 추가
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('결제 처리 중 오류가 발생했습니다: $e'),
            backgroundColor: AppTheme.errorColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        // mounted 체크 추가
        setState(() => _isProcessing = false);
      }
    }
  }

  // ------------------------------ Dispose ---------------------------------
  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  // ------------------------------ UI: Profile Section ---------------------
  Widget _buildProfileSection(UserProfile profile) {
    final complete = profile.isComplete;
    if (complete && !_editProfile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('주문자: ${profile.name}'),
          Text('전화번호: ${profile.phone}'),
          Text('주소: ${profile.address}'),
          const SizedBox(height: 8),
          Row(
            children: [
              Chip(label: Text('등급: ${profile.tier.name.toUpperCase()}')),
              const SizedBox(width: 8),
              Chip(
                label: Text(
                  '할인: ${(profile.discountRate * 100).toStringAsFixed(0)}%',
                ),
              ),
              const SizedBox(width: 8),
              Chip(label: Text('배송비: ₩$_shippingFee')),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                setState(() {
                  _editProfile = true;
                  _syncFromProfile(profile);
                });
              },
              child: const Text('프로필 수정'),
            ),
          ),
        ],
      );
    }
    // 입력 폼
    return Column(
      children: [
        TextFormField(
          controller: _nameCtrl,
          decoration: const InputDecoration(labelText: '주문자 이름'),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? '이름을 입력하세요' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _phoneCtrl,
          decoration: const InputDecoration(labelText: '전화번호'),
          keyboardType: TextInputType.phone,
          validator: (v) =>
              (v == null || v.trim().length < 9) ? '전화번호를 정확히 입력하세요' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _addressCtrl,
          decoration: const InputDecoration(labelText: '주소'),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? '주소를 입력하세요' : null,
        ),
        if (complete)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _editProfile = false),
              child: const Text('취소'),
            ),
          ),
      ],
    );
  }

  // ------------------------------ Build -----------------------------------
  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProv, _) {
        final profile = userProv.profile;
        return Scaffold(
          appBar: AppBar(title: const Text('주문하기')),
          body: Form(
            key: _formKey,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildProfileSection(profile),
                ),
                const Divider(),
                Expanded(
                  child: _items.isEmpty
                      ? const Center(child: Text('주문할 상품이 없습니다.'))
                      : ListView.separated(
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final it = _items[index];
                            return ListTile(
                              title: Text(it.productName),
                              subtitle: Text(
                                '수량: ${it.quantity} | 단가: ₩${it.price}',
                              ),
                              trailing: Text('₩${it.lineTotal}'),
                            );
                          },
                        ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[200],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [const Text('상품 금액'), Text('₩$_subtotal')],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '할인 (${(profile.discountRate * 100).toStringAsFixed(0)}%)',
                          ),
                          Text('-₩$_discountValue'),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [const Text('배송비'), Text('₩$_shippingFee')],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '최종 결제 금액',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '₩$_finalAmount',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _items.isEmpty ? null : _submit,
                        child: const Text('결제하기'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

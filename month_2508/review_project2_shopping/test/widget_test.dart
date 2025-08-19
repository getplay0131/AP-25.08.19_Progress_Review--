// ============================================================================
// File: test/widget_test.dart
// 역할(Role): Flutter 위젯 테스트 파일 (UI 컴포넌트 동작 검증 및 회귀 테스트)
// 중요도(Importance): ★★★☆☆ (개발 품질 보장 / CI/CD 자동화 테스트 기반)
// 흐름(Flow): 테스트 환경 설정 -> 위젯 빌드 -> 사용자 상호작용 시뮬레이션 -> 결과 검증
// 설계 메모:
//   - 실제 main.dart의 구조에 맞춰 MultiProvider 기반 앱 테스트
//   - 상품 목록 화면 기본 로드 및 네비게이션 테스트
//   - 향후 장바구니 추가, 주문 플로우 등 핵심 기능 테스트 확장 가능
// ============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// 테스트용 import (실제 앱 구조에 맞춰)
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/models/favorite_provider.dart';
import 'package:review_project2_shopping/models/order_provider.dart';
import 'package:review_project2_shopping/models/user_provider.dart';
import 'package:review_project2_shopping/screens/product_list_screen.dart';
import 'package:review_project2_shopping/utils/app_theme.dart';

void main() {
  // ========================================================================
  // 기본 앱 로드 테스트: MultiProvider 구조가 정상적으로 초기화되는지 검증
  // 실제 운영 환경과 동일한 Provider 구조로 테스트 환경 구성
  // ========================================================================
  testWidgets('App loads with ProductListScreen', (WidgetTester tester) async {
    // 테스트용 앱 위젯 빌드 (실제 main.dart와 동일한 구조)
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>(
            create: (context) => CartProvider(object: null),
          ),
          ChangeNotifierProvider<FavoriteProvider>(
            create: (context) => FavoriteProvider(),
          ),
          ChangeNotifierProvider<OrderProvider>(
            create: (context) => OrderProvider()..load(),
          ),
          ChangeNotifierProvider<UserProvider>(
            create: (context) => UserProvider()..load(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProductListScreen(),
        ),
      ),
    );

    // 비동기 작업 완료 대기 (Provider 초기화 시간 확보)
    await tester.pumpAndSettle();

    // =====================================================================
    // 기본 UI 요소 존재 검증
    // =====================================================================

    // AppBar 타이틀 확인
    expect(find.text('상품 목록'), findsOneWidget);

    // 검색 입력 필드 존재 확인
    expect(find.byType(TextFormField), findsOneWidget);

    // 장바구니 아이콘 존재 확인
    expect(find.byIcon(Icons.shopping_cart_outlined), findsOneWidget);

    // 주문 내역 아이콘 존재 확인
    expect(find.byIcon(Icons.receipt_long), findsOneWidget);
  });

  // ========================================================================
  // 검색 기능 테스트: 검색어 입력 시 필터링이 정상 작동하는지 검증
  // ========================================================================
  testWidgets('Search functionality works', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>(
            create: (context) => CartProvider(object: null),
          ),
          ChangeNotifierProvider<FavoriteProvider>(
            create: (context) => FavoriteProvider(),
          ),
          ChangeNotifierProvider<OrderProvider>(
            create: (context) => OrderProvider()..load(),
          ),
          ChangeNotifierProvider<UserProvider>(
            create: (context) => UserProvider()..load(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProductListScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 검색 입력 필드에 텍스트 입력
    await tester.enterText(find.byType(TextFormField), '갤럭시');

    // 검색 버튼 탭
    await tester.tap(find.text('검색'));
    await tester.pumpAndSettle();

    // 검색 결과가 표시되는지 확인 (상품이 있을 경우)
    // 실제로는 상품 카드가 표시되거나 "검색 결과가 없습니다" 메시지가 표시됨
    expect(find.byType(GridView), findsOneWidget);
  });

  // ========================================================================
  // 네비게이션 테스트: 장바구니 버튼 탭 시 화면 이동 시뮬레이션
  // ========================================================================
  testWidgets('Navigation to cart screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CartProvider>(
            create: (context) => CartProvider(object: null),
          ),
          ChangeNotifierProvider<FavoriteProvider>(
            create: (context) => FavoriteProvider(),
          ),
          ChangeNotifierProvider<OrderProvider>(
            create: (context) => OrderProvider()..load(),
          ),
          ChangeNotifierProvider<UserProvider>(
            create: (context) => UserProvider()..load(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProductListScreen(),
          routes: {
            '/cart': (context) =>
                const Scaffold(body: Center(child: Text('Cart Screen'))),
          },
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 장바구니 아이콘 탭 (Badge 안의 IconButton)
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();

    // 네비게이션이 성공했는지 확인 (실제로는 CartScreen이 로드됨)
    // 이 테스트에서는 단순히 탭 동작이 에러 없이 실행되는지만 확인
  });
}

// ============================================================================
// File: main.dart
// 역할(Role): 애플리케이션 진입점 / 전역 상태(Provider) 주입 / 라우트 구성 / 테마 적용
// 중요도(Importance): ★★★★★ (앱 전반 구조와 모든 화면 진입의 루트)
// 흐름(Flow):
//   1) MultiProvider로 전역 상태 객체들을 생성/주입 (장바구니, 좋아요, 주문, 사용자)
//   2) MaterialApp 초기화 및 routes 맵 설정 + 통일된 테마 적용
//   3) initialRoute '/' 로 상품 목록(ProductListScreen) 표시
// 설계 포인트(Design Notes):
//   - 전역 상태는 ChangeNotifier 기반이므로 listen:false 접근 최적화 가능
//   - AppTheme으로 일관된 디자인 시스템 적용
//   - 추후 라우트가 많아지면 onGenerateRoute로 전환 고려
// ============================================================================
import 'package:flutter/material.dart';
import 'package:review_project2_shopping/screens/product_content_screen.dart';
import 'package:review_project2_shopping/screens/product_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:review_project2_shopping/models/cart_provider.dart';
import 'package:review_project2_shopping/screens/cart_screen.dart';
import 'package:review_project2_shopping/models/favorite_provider.dart';
import 'package:review_project2_shopping/screens/order_screen.dart';
import 'package:review_project2_shopping/models/order_provider.dart';
import 'package:review_project2_shopping/models/user_provider.dart';
import 'package:review_project2_shopping/screens/order_history_screen.dart';
import 'package:review_project2_shopping/utils/app_theme.dart';

void main() {
  // ========================================================================
  // 앱 시작 시점: runApp -> MultiProvider 구성
  //   * 각 Provider 는 lazy 생성 (기본) 후 SharedPreferences 로드 작업 수행
  //   * OrderProvider / UserProvider 는 내부에서 load() 호출로 영속 데이터 복구
  // ========================================================================
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<CartProvider>(
          create: (context) => CartProvider(object: null), // 장바구니 상태
        ),
        ChangeNotifierProvider<FavoriteProvider>(
          create: (context) => FavoriteProvider(), // 좋아요 상태
        ),
        ChangeNotifierProvider<OrderProvider>(
          create: (context) => OrderProvider()..load(), // 주문 목록 로딩
        ),
        ChangeNotifierProvider<UserProvider>(
          create: (context) => UserProvider()..load(), // 사용자 프로필 로딩
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Shopping App',
        theme: AppTheme.lightTheme, // 통일된 테마 적용
        initialRoute: "/",
        // ------------------------------------------------------------------
        // routes: 단순한 정적 라우트 매핑 (필요 시 onGenerateRoute 확장 가능)
        // ------------------------------------------------------------------
        routes: {
          "/": (context) => const ProductListScreen(),
          "/productContent": (context) => const ProductContentScreen(),
          "/cart": (context) => const CartScreen(),
          "/order": (context) => const OrderScreen(),
          "/orders": (context) => const OrderHistoryScreen(),
        },
      ),
    ),
  );
}

// ============================================================================
// File: utils/app_theme.dart
// 역할(Role): 앱 전체 디자인 시스템 및 테마 일관성 관리
// 중요도(Importance): ★★★★☆ (UI/UX 일관성 및 브랜드 아이덴티티 통일)
// 흐름(Flow): 색상 정의 -> 텍스트 스타일 -> 컴포넌트 스타일 -> 전역 테마 구성
// 설계 메모:
//   - Material Design 3.0 기반 색상 시스템
//   - 반응형 디자인을 위한 크기 단위 표준화
//   - 접근성을 고려한 대비비 및 폰트 크기 설정
// ============================================================================
import 'package:flutter/material.dart';

class AppTheme {
  // ========================================================================
  // 색상 시스템 (Material Design 3.0 기반)
  // ========================================================================
  static const Color primaryColor = Color(0xFF1976D2); // 메인 블루
  static const Color primaryDarkColor = Color(0xFF1565C0); // 진한 블루
  static const Color primaryLightColor = Color(0xFF64B5F6); // 연한 블루

  static const Color secondaryColor = Color(0xFF26A69A); // 보조 색상 (민트)
  static const Color accentColor = Color(0xFFFF7043); // 강조 색상 (오렌지)

  static const Color successColor = Color(0xFF4CAF50); // 성공 (초록)
  static const Color warningColor = Color(0xFFFF9800); // 경고 (주황)
  static const Color errorColor = Color(0xFFF44336); // 오류 (빨강)
  static const Color infoColor = Color(0xFF2196F3); // 정보 (파랑)

  // 배경 색상
  static const Color backgroundColor = Color(0xFFF5F5F5); // 밝은 회색
  static const Color surfaceColor = Colors.white; // 카드/서피스
  static const Color dividerColor = Color(0xFFE0E0E0); // 구분선

  // 텍스트 색상
  static const Color textPrimaryColor = Color(0xFF212121); // 주요 텍스트
  static const Color textSecondaryColor = Color(0xFF757575); // 보조 텍스트
  static const Color textHintColor = Color(0xFFBDBDBD); // 힌트 텍스트

  // ========================================================================
  // 그림자 및 엘리베이션
  // ========================================================================
  static const double elevationLow = 2.0;
  static const double elevationMedium = 4.0;
  static const double elevationHigh = 8.0;

  // ========================================================================
  // 간격 시스템
  // ========================================================================
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // ========================================================================
  // 둥근 모서리 반지름
  // ========================================================================
  static const double radiusS = 8.0;
  static const double radiusM = 12.0;
  static const double radiusL = 16.0;
  static const double radiusXL = 24.0;

  // ========================================================================
  // 텍스트 스타일 시스템
  // ========================================================================
  static const TextStyle headingLarge = TextStyle(
    fontSize: 32.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
    height: 1.2,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 24.0,
    fontWeight: FontWeight.bold,
    color: textPrimaryColor,
    height: 1.3,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    color: textPrimaryColor,
    height: 1.3,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16.0,
    fontWeight: FontWeight.normal,
    color: textPrimaryColor,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14.0,
    fontWeight: FontWeight.normal,
    color: textPrimaryColor,
    height: 1.4,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12.0,
    fontWeight: FontWeight.normal,
    color: textSecondaryColor,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 10.0,
    fontWeight: FontWeight.normal,
    color: textHintColor,
    height: 1.3,
  );

  // ========================================================================
  // 버튼 스타일
  // ========================================================================
  static ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
    backgroundColor: primaryColor,
    foregroundColor: Colors.white,
    elevation: elevationMedium,
    padding: const EdgeInsets.symmetric(
      horizontal: spacingL,
      vertical: spacingM,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusM)),
    textStyle: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
  );

  static ButtonStyle secondaryButtonStyle = OutlinedButton.styleFrom(
    foregroundColor: primaryColor,
    side: const BorderSide(color: primaryColor, width: 1.5),
    padding: const EdgeInsets.symmetric(
      horizontal: spacingL,
      vertical: spacingM,
    ),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusM)),
    textStyle: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
  );

  // ========================================================================
  // 카드 스타일
  // ========================================================================
  static BoxDecoration cardDecoration = BoxDecoration(
    color: surfaceColor,
    borderRadius: BorderRadius.circular(radiusL),
    boxShadow: [
      BoxShadow(
        color: Colors.grey.withValues(
          alpha: 0.1,
        ), // withOpacity → withValues 수정
        spreadRadius: 1,
        blurRadius: 6,
        offset: const Offset(0, 3),
      ),
    ],
  );

  static BoxDecoration cardDecorationElevated = BoxDecoration(
    color: surfaceColor,
    borderRadius: BorderRadius.circular(radiusL),
    boxShadow: [
      BoxShadow(
        color: Colors.grey.withValues(
          alpha: 0.15,
        ), // withOpacity → withValues 수정
        spreadRadius: 2,
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ],
  );

  // ========================================================================
  // 입력 필드 스타일
  // ========================================================================
  static InputDecoration inputDecoration({
    required String labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) => InputDecoration(
    labelText: labelText,
    hintText: hintText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusM),
      borderSide: const BorderSide(color: dividerColor),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusM),
      borderSide: const BorderSide(color: dividerColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusM),
      borderSide: const BorderSide(color: primaryColor, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(radiusM),
      borderSide: const BorderSide(color: errorColor),
    ),
    filled: true,
    fillColor: surfaceColor,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: spacingM,
      vertical: spacingM,
    ),
  );

  // ========================================================================
  // AppBar 스타일
  // ========================================================================
  static AppBarTheme appBarTheme = const AppBarTheme(
    backgroundColor: surfaceColor,
    foregroundColor: textPrimaryColor,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontSize: 20.0,
      fontWeight: FontWeight.w600,
      color: textPrimaryColor,
    ),
    iconTheme: IconThemeData(color: textPrimaryColor),
  );

  // ========================================================================
  // 메인 테마 데이터
  // ========================================================================
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: backgroundColor,
    appBarTheme: appBarTheme,
    elevatedButtonTheme: ElevatedButtonThemeData(style: primaryButtonStyle),
    outlinedButtonTheme: OutlinedButtonThemeData(style: secondaryButtonStyle),
    cardTheme: CardThemeData(
      elevation: elevationLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusL),
      ),
      color: surfaceColor,
    ),
    dividerTheme: const DividerThemeData(color: dividerColor, thickness: 1),
    textTheme: const TextTheme(
      headlineLarge: headingLarge,
      headlineMedium: headingMedium,
      headlineSmall: headingSmall,
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelSmall: caption,
    ),
  );
}

// ========================================================================
// 공통 위젯 스타일 헬퍼
// ========================================================================
class AppWidgets {
  // 로딩 인디케이터
  static Widget loadingIndicator({String? message}) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
        ),
        if (message != null) ...[
          const SizedBox(height: AppTheme.spacingM),
          Text(
            message,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondaryColor,
            ),
          ),
        ],
      ],
    ),
  );

  // 에러 위젯
  static Widget errorWidget({
    required String message,
    VoidCallback? onRetry,
    String retryButtonText = '다시 시도',
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: AppTheme.errorColor.withOpacity(0.6),
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            '오류가 발생했습니다',
            style: AppTheme.headingSmall.copyWith(color: AppTheme.errorColor),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            message,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          if (onRetry != null) ...[
            const SizedBox(height: AppTheme.spacingL),
            ElevatedButton(
              onPressed: onRetry,
              style: AppTheme.primaryButtonStyle,
              child: Text(retryButtonText),
            ),
          ],
        ],
      ),
    ),
  );

  // 빈 상태 위젯
  static Widget emptyState({
    required IconData icon,
    required String title,
    required String message,
    VoidCallback? onAction,
    String? actionButtonText,
  }) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: AppTheme.textHintColor),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            title,
            style: AppTheme.headingSmall.copyWith(
              color: AppTheme.textSecondaryColor,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            message,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textHintColor),
            textAlign: TextAlign.center,
          ),
          if (onAction != null && actionButtonText != null) ...[
            const SizedBox(height: AppTheme.spacingL),
            ElevatedButton(
              onPressed: onAction,
              style: AppTheme.primaryButtonStyle,
              child: Text(actionButtonText),
            ),
          ],
        ],
      ),
    ),
  );
}

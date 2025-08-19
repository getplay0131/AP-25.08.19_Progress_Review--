# Flutter Shopping App - 기능 및 패턴 분석

## 📚 목차
1. [아키텍처 패턴](#아키텍처-패턴)
2. [상태 관리](#상태-관리)
3. [데이터 구조 및 자료구조 활용](#데이터-구조-및-자료구조-활용)
4. [비즈니스 로직 패턴](#비즈니스-로직-패턴)
5. [데이터 영속화](#데이터-영속화)
6. [UI 패턴 및 위젯 구조](#ui-패턴-및-위젯-구조)
7. [타입 안전성 및 null-safety](#타입-안전성-및-null-safety)
8. [비동기 처리](#비동기-처리)
9. [계산 로직 및 알고리즘](#계산-로직-및-알고리즘)
10. [팩토리 메서드 패턴](#팩토리-메서드-패턴)

---

## 🏗️ 아키텍처 패턴

### 1. **Provider 패턴을 활용한 전역 상태 관리**
```dart
// main.dart - MultiProvider로 의존성 주입
MultiProvider(
  providers: [
    ChangeNotifierProvider<CartProvider>(create: (context) => CartProvider(object: null)),
    ChangeNotifierProvider<FavoriteProvider>(create: (context) => FavoriteProvider()),
    ChangeNotifierProvider<OrderProvider>(create: (context) => OrderProvider()..load()),
    ChangeNotifierProvider<UserProvider>(create: (context) => UserProvider()..load()),
  ],
  child: MaterialApp(...)
)
```

**핵심 학습 포인트:**
- 여러 Provider를 계층적으로 구성하여 전역 상태 관리
- `..load()` 문법으로 객체 생성 후 즉시 초기화 메서드 호출
- ChangeNotifier 상속으로 상태 변경 알림 시스템 구축

### 2. **MVC 변형 패턴 (Model-View-Provider)**
- **Model**: 도메인 엔티티 (Product, CartItem, Order 등)
- **View**: UI 스크린들 (ProductListScreen, CartScreen 등)
- **Controller**: Provider 클래스들이 비즈니스 로직 담당

---

## 🔄 상태 관리

### 1. **Consumer 패턴으로 리액티브 UI**
```dart
Consumer<CartProvider>(
  builder: (context, cartProvider, child) {
    final cartItems = cartProvider.cartItems;
    return ListView.builder(...);
  },
)
```

### 2. **Provider.of 패턴으로 상태 접근**
```dart
// listen: false로 성능 최적화
final cartProvider = Provider.of<CartProvider>(context, listen: false);
cartProvider.addItem(cartItem);
```

### 3. **즉시 UI 업데이트 패턴**
```dart
void addItem(CartItem item) {
  // 1. 로직 수행
  _cartItems.add(item);
  
  // 2. 즉시 UI 업데이트
  notifyListeners();
  
  // 3. 백그라운드 저장
  _saveCart();
}
```

---

## 📊 데이터 구조 및 자료구조 활용

### 1. **Map<Enum, String> 패턴 - 카테고리 매핑**
```dart
final Map<category, String> categoryKor = {
  category.ELECTRONICS: '전자제품',
  category.CLOTHING: '의류',
  category.HOME: '홈',
  category.BEAUTY: '뷰티',
  category.SPORTS: '스포츠',
  category.TOYS: '장난감',
};
```

**활용 방법:**
```dart
// enum을 한글로 변환
String getKoreanName(category cat) => categoryKor[cat] ?? '';

// UI에서 동적 표시
...category.values.map((cat) => Text(categoryKor[cat]!))
```

### 2. **Set<String> 패턴 - 중복 방지 및 빠른 검색**
```dart
class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favoriteProductIds = {};
  
  // O(1) 시간복잡도로 포함 여부 검사
  bool isFavorite(String productId) => _favoriteProductIds.contains(productId);
  
  void toggleFavorite(String productId) {
    if (_favoriteProductIds.contains(productId)) {
      _favoriteProductIds.remove(productId);
    } else {
      _favoriteProductIds.add(productId);
    }
  }
}
```

### 3. **List<T> 필터링 및 정렬 체이닝**
```dart
List<product> _applyFiltersAndSort() {
  List<product> result = List.from(productList);
  
  // 카테고리 필터
  if (selectedCategories.isNotEmpty) {
    result = result.where((p) => selectedCategories.contains(p.categoryType)).toList();
  }
  
  // 가격 범위 필터
  result = result.where((p) => 
    p.getPrice >= _priceRange.start && p.getPrice <= _priceRange.end
  ).toList();
  
  // 검색어 필터
  final keyword = _searchController.text.trim().toLowerCase();
  if (keyword.isNotEmpty) {
    result = result.where((p) {
      return p.getProductName.toLowerCase().contains(keyword) ||
             p.getDescription.toLowerCase().contains(keyword);
    }).toList();
  }
  
  return result;
}
```

### 4. **Enum과 Switch 패턴**
```dart
enum SortOption { name, priceAsc, priceDesc, stock, popularity }

void _sortProducts(List<product> products) {
  switch (_currentSort) {
    case SortOption.name:
      products.sort((a, b) => a.getProductName.compareTo(b.getProductName));
      break;
    case SortOption.priceAsc:
      products.sort((a, b) => a.getPrice.compareTo(b.getPrice));
      break;
    case SortOption.priceDesc:
      products.sort((a, b) => b.getPrice.compareTo(a.getPrice));
      break;
  }
}
```

---

## 🔧 비즈니스 로직 패턴

### 1. **Null-Safe Getter 패턴**
```dart
class product {
  String? productId;
  String? productName;
  int? price;
  
  // 안전한 접근자
  String get getProductId => productId ?? '';
  String get getProductName => productName ?? '';
  int get getPrice => price ?? 0;
}
```

### 2. **계산된 속성 패턴**
```dart
class CartItem {
  final int price;
  int quantity;
  
  // 계산된 속성
  int get totalPrice => price * quantity;
}

class UserProfile {
  int totalSpent;
  
  // 등급 자동 계산
  UserTier get tier {
    if (totalSpent >= 500000) return UserTier.gold;
    if (totalSpent >= 100000) return UserTier.silver;
    return UserTier.bronze;
  }
  
  // 등급별 혜택 계산
  double get discountRate {
    switch (tier) {
      case UserTier.bronze: return 0.0;
      case UserTier.silver: return 0.05;
      case UserTier.gold: return 0.10;
    }
  }
}
```

### 3. **Validation 패턴**
```dart
bool validateSearch(String keyword) => keyword.trim().length >= 2;

// 폼 검증
validator: (v) => (v == null || v.trim().isEmpty) ? '이름을 입력하세요' : null,
```

### 4. **중복 체크 패턴**
```dart
CartItem? findItem(String productId) {
  try {
    return _cartItems.firstWhere((e) => e.productId == productId);
  } catch (_) {
    return null; // 찾지 못한 경우 안전한 처리
  }
}
```

---

## 💾 데이터 영속화

### 1. **JSON 직렬화/역직렬화 패턴**
```dart
class CartItem {
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'productName': productName,
    'price': price,
    'quantity': quantity,
    'categoryType': categoryType.index, // enum을 숫자로 저장
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    productId: json['productId'],
    productName: json['productName'],
    price: json['price'],
    quantity: json['quantity'],
    categoryType: category.values[json['categoryType']], // 숫자를 enum으로 복원
  );
}
```

### 2. **SharedPreferences 래퍼 패턴**
```dart
class SharedPrefsUtil {
  static Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }
  
  static Future<String?> loadString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }
  
  // 안전한 JSON 처리
  static dynamic decodeJson(String? jsonStr) {
    if (jsonStr == null) return null;
    try {
      return jsonDecode(jsonStr);
    } catch (e) {
      return null; // 파싱 실패 시 null 반환
    }
  }
}
```

### 3. **배치 저장 패턴**
```dart
// Order 클래스에서 정적 메서드로 배치 처리
static Future<void> saveOrders(List<Order> orders) async {
  final encoded = jsonEncode(orders.map((e) => e.toJson()).toList());
  await SharedPrefsUtil.saveString('orders', encoded);
}

static Future<List<Order>> loadOrders() async {
  final str = await SharedPrefsUtil.loadString('orders');
  final decoded = SharedPrefsUtil.decodeJson(str);
  if (decoded is List) {
    return decoded.map((e) => Order.fromJson(e)).toList();
  }
  return [];
}
```

---

## 🎨 UI 패턴 및 위젯 구조

### 1. **Consumer 빌더 패턴**
```dart
Consumer<CartProvider>(
  builder: (context, cartProvider, child) {
    if (cartProvider.isLoading) return _buildShimmerGrid();
    if (cartProvider.cartItems.isEmpty) return _buildEmptyState();
    return _buildProductGrid();
  },
)
```

### 2. **조건부 렌더링 패턴**
```dart
Column(
  children: [
    _buildSearchForm(),
    if (_showFilters) _buildFilterSection(), // 조건부 위젯
    if (_errorMessage.isNotEmpty) _buildErrorMessage(),
    Expanded(child: _buildContent()),
  ],
)
```

### 3. **위젯 팩토리 패턴**
```dart
Widget _buildShimmerItem() {
  return Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: Container(...),
  );
}

Widget _buildEmptyState() => AppWidgets.emptyState(
  icon: Icons.shopping_cart_outlined,
  title: '장바구니가 비어 있습니다',
  message: '상품을 둘러보고 장바구니에 담아보세요!',
);
```

### 4. **Flexible/Expanded 레이아웃 패턴**
```dart
Row(
  children: [
    Expanded(flex: 3, child: Text(item.productName)),
    Expanded(flex: 1, child: Text('x${item.quantity}')),
    Expanded(flex: 1, child: Text('₩${item.lineTotal}')),
  ],
)
```

---

## 🛡️ 타입 안전성 및 Null-Safety

### 1. **Null 체크 패턴**
```dart
final args = ModalRoute.of(context)?.settings.arguments as Map?;
final product? item = args?['product'] as product?;

if (item == null) {
  return Scaffold(body: AppWidgets.errorWidget(...));
}
```

### 2. **Null 병합 연산자 활용**
```dart
String get getProductName => productName ?? '';
int get getPrice => price ?? 0;
UserProfile profile = UserProfile.fromJson(json) ?? UserProfile();
```

### 3. **Safe Cast 패턴**
```dart
final decoded = SharedPrefsUtil.decodeJson(str);
if (decoded is List) {
  return decoded.map((e) => Order.fromJson(e)).toList();
}
return [];
```

---

## ⏱️ 비동기 처리

### 1. **async/await 패턴**
```dart
Future<void> _submit() async {
  setState(() => _isProcessing = true);
  
  try {
    await userProv.updateProfile(...);
    await orderProvider.addOrder(order);
    await userProv.addSpent(_finalAmount);
  } catch (e) {
    _handleError(e);
  } finally {
    if (mounted) setState(() => _isProcessing = false);
  }
}
```

### 2. **mounted 체크 패턴**
```dart
Future<void> _simulateLoading() async {
  setState(() => _isLoading = true);
  await Future.delayed(const Duration(milliseconds: 800));
  if (mounted) setState(() => _isLoading = false); // 위젯이 여전히 존재하는지 확인
}
```

### 3. **1회성 로드 패턴**
```dart
class OrderProvider extends ChangeNotifier {
  bool _loaded = false;
  
  Future<void> load() async {
    if (_loaded) return; // 중복 로드 방지
    final loaded = await Order.loadOrders();
    _orders.addAll(loaded);
    _loaded = true;
    notifyListeners();
  }
}
```

---

## 🧮 계산 로직 및 알고리즘

### 1. **정적 계산 헬퍼 패턴**
```dart
class Order {
  static Map<String, dynamic> calculate({
    required List<OrderItem> items,
    required double discountRate,
    required int shippingFee,
  }) {
    final subtotal = items.fold<int>(0, (sum, item) => sum + item.lineTotal);
    final discountValue = (subtotal * discountRate).floor();
    final finalAmount = (subtotal - discountValue) + shippingFee;
    
    return {
      'subtotal': subtotal,
      'discountValue': discountValue,
      'finalAmount': finalAmount,
    };
  }
}
```

### 2. **fold 연산자 활용**
```dart
// 리스트의 모든 요소를 하나의 값으로 축약
int get totalAmount => _cartItems.fold(0, (total, item) => total + item.totalPrice);

// 복합 계산
final subtotal = order.items.fold<int>(0, (sum, item) => sum + item.lineTotal);
```

### 3. **필터 체이닝 패턴**
```dart
// 여러 조건을 순차적으로 적용
result = result
  .where((p) => selectedCategories.contains(p.categoryType))
  .where((p) => p.getPrice >= _priceRange.start && p.getPrice <= _priceRange.end)
  .where((p) => favoriteProvider.isFavorite(p.getProductId))
  .toList();
```

---

## 🏭 팩토리 메서드 패턴

### 1. **변환 팩토리**
```dart
// product -> CartItem 변환
factory CartItem.fromProduct(product p, {int quantity = 1}) => CartItem(
  productId: p.getProductId,
  productName: p.getProductName,
  price: p.getPrice,
  quantity: quantity,
  categoryType: p.getCategoryType,
);

// CartItem -> OrderItem 변환
factory OrderItem.fromCartItem(CartItem c) => OrderItem(
  productId: c.productId,
  productName: c.productName,
  price: c.price,
  quantity: c.quantity,
  categoryType: c.categoryType,
);
```

### 2. **JSON 팩토리**
```dart
factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
  name: json['name'],
  phone: json['phone'],
  address: json['address'],
  totalSpent: json['totalSpent'] ?? 0, // 기본값 제공
);

factory UserProfile.fromJsonString(String jsonStr) =>
    UserProfile.fromJson(jsonDecode(jsonStr));
```

---

## 🔍 주요 학습 가능한 패턴들

### 1. **상태 스냅샷 패턴**
- 장바구니 아이템과 주문 아이템을 분리하여 가격 변동에 영향받지 않는 스냅샷 생성
- 과거 데이터의 무결성 보장

### 2. **계층적 상태 관리**
- Provider 간의 의존성을 통한 계층적 상태 구조
- 각 Provider가 명확한 책임 분리

### 3. **반응형 UI 패턴**
- Consumer를 통한 선택적 UI 업데이트
- 상태 변경 시 관련 UI만 리빌드

### 4. **에러 핸들링 패턴**
- try-catch-finally를 통한 안전한 비동기 처리
- graceful degradation으로 앱 크래시 방지

### 5. **데이터 변환 체인**
- Product → CartItem → OrderItem 순차적 변환
- 각 단계별 스냅샷 보존을 통한 데이터 일관성 유지

이러한 패턴들은 Flutter 개발에서 재사용 가능하며, 확장성과 유지보수성을 높이는 핵심 요소들입니다.

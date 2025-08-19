class Book {
  final String id;
  final String title;
  final String author;
  final String? isbn;
  final String? publisher;
  final DateTime? publishedDate;
  final String? description;
  final String? coverImageUrl;
  final int totalPages;
  final int currentPage; // 현재 읽은 페이지
  final DateTime readStartDate;
  final DateTime? readEndDate;
  final double? rating; // 1.0 ~ 5.0
  final String? review;
  final bool isCompleted;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.isbn,
    this.publisher,
    this.publishedDate,
    this.description,
    this.coverImageUrl,
    required this.totalPages,
    this.currentPage = 0,
    required this.readStartDate,
    this.readEndDate,
    this.rating,
    this.review,
    required this.isCompleted,
  });

  // 책을 완독으로 표시
  Book markAsCompleted({
    required DateTime endDate,
    double? rating,
    String? review,
  }) {
    return Book(
      id: id,
      title: title,
      author: author,
      isbn: isbn,
      publisher: publisher,
      publishedDate: publishedDate,
      description: description,
      coverImageUrl: coverImageUrl,
      totalPages: totalPages,
      currentPage: totalPages, // 현재 페이지를 총 페이지 수로 설정
      readStartDate: readStartDate,
      readEndDate: endDate,
      rating: rating,
      review: review,
      isCompleted: true,
    );
  }

  // 독서 기간 계산
  int getReadingDays() {
    if (readEndDate == null) {
      return DateTime.now().difference(readStartDate).inDays;
    }
    return readEndDate!.difference(readStartDate).inDays;
  }

  // 책 정보를 간단한 문자열로 반환
  String get shortInfo => '$title - $author';

  // 평점을 별 문자열로 반환
  String get ratingStars {
    if (rating == null) return '평점 없음';
    return '⭐' * rating!.round();
  }

  // 독서 진행률 계산 (퍼센트)
  double get readingProgress {
    if (isCompleted) return 100.0;
    if (currentPage <= 0) return 0.0;
    return (currentPage / totalPages * 100).clamp(0.0, 100.0);
  }

  // 독서 진행률을 0.0 ~ 1.0 사이의 값으로 반환 (ProgressBar용)
  double get progressValue {
    return readingProgress / 100.0;
  }

  // 남은 페이지 수
  int get remainingPages {
    if (isCompleted) return 0;
    return (totalPages - currentPage).clamp(0, totalPages);
  }

  // 현재 페이지 업데이트
  Book updateCurrentPage(int newCurrentPage) {
    final updatedPage = newCurrentPage.clamp(0, totalPages);
    final completed = updatedPage >= totalPages;

    return Book(
      id: id,
      title: title,
      author: author,
      isbn: isbn,
      publisher: publisher,
      publishedDate: publishedDate,
      description: description,
      coverImageUrl: coverImageUrl,
      totalPages: totalPages,
      currentPage: updatedPage,
      readStartDate: readStartDate,
      readEndDate: completed && readEndDate == null
          ? DateTime.now()
          : readEndDate,
      rating: rating,
      review: review,
      isCompleted: completed,
    );
  }

  // JSON 변환을 위한 메서드들
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'isbn': isbn,
      'publisher': publisher,
      'publishedDate': publishedDate?.toIso8601String(),
      'description': description,
      'coverImageUrl': coverImageUrl,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'readStartDate': readStartDate.toIso8601String(),
      'readEndDate': readEndDate?.toIso8601String(),
      'rating': rating,
      'review': review,
      'isCompleted': isCompleted,
    };
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      isbn: json['isbn'],
      publisher: json['publisher'],
      publishedDate: json['publishedDate'] != null
          ? DateTime.parse(json['publishedDate'])
          : null,
      description: json['description'],
      coverImageUrl: json['coverImageUrl'],
      totalPages: json['totalPages'],
      currentPage: json['currentPage'] ?? 0,
      readStartDate: DateTime.parse(json['readStartDate']),
      readEndDate: json['readEndDate'] != null
          ? DateTime.parse(json['readEndDate'])
          : null,
      rating: json['rating']?.toDouble(),
      review: json['review'],
      isCompleted: json['isCompleted'],
    );
  }
}

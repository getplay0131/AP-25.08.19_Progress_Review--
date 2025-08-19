import 'package:flutter/material.dart';
import '../models/book.dart';
import 'book_detail_screen.dart';

class ReadBooksScreen extends StatelessWidget {
  ReadBooksScreen({Key? key}) : super(key: key);

  // 테스트용 책 데이터
  final List<Book> testBooks = [
    Book(
      id: '1',
      title: '클린 코드',
      author: '로버트 C. 마틴',
      publisher: '인사이트',
      totalPages: 584,
      currentPage: 584, // 완독
      readStartDate: DateTime(2024, 1, 15),
      readEndDate: DateTime(2024, 2, 10),
      rating: 5.0,
      review: '코드를 작성하는 모든 개발자가 읽어야 할 필독서입니다.',
      isCompleted: true,
      description: '애자일 소프트웨어 장인 정신',
    ),
    Book(
      id: '2',
      title: '해리 포터와 마법사의 돌',
      author: 'J.K. 롤링',
      publisher: '문학수첩',
      totalPages: 308,
      currentPage: 308, // 완독
      readStartDate: DateTime(2024, 2, 15),
      readEndDate: DateTime(2024, 2, 20),
      rating: 4.5,
      review: '마법 세계로의 환상적인 여행! 어린 시절의 추억이 되살아납니다.',
      isCompleted: true,
      description: '해리 포터 시리즈 1권',
    ),
    Book(
      id: '3',
      title: '코틀린 인 액션',
      author: '드미트리 제메로프, 스베틀라나 이사코바',
      publisher: '에이콘출판사',
      totalPages: 486,
      currentPage: 245, // 읽는 중
      readStartDate: DateTime(2024, 3, 1),
      rating: 4.0,
      isCompleted: false,
      description: 'Kotlin 언어의 핵심 개념과 실무 활용법',
    ),
    Book(
      id: '4',
      title: '아몬드',
      author: '손원평',
      publisher: '창비',
      totalPages: 267,
      currentPage: 267, // 완독
      readStartDate: DateTime(2024, 2, 25),
      readEndDate: DateTime(2024, 3, 5),
      rating: 4.8,
      review: '감정을 느끼지 못하는 소년의 성장 이야기. 매우 감동적입니다.',
      isCompleted: true,
      description: '제10회 창비청소년문학상 수상작',
    ),
    Book(
      id: '5',
      title: 'Flutter 완전정복',
      author: '오준석',
      publisher: '제이펍',
      totalPages: 720,
      currentPage: 156, // 읽는 중
      readStartDate: DateTime(2024, 3, 10),
      isCompleted: false,
      description: 'Flutter를 이용한 크로스플랫폼 앱 개발',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('읽은 도서 목록'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        child: ListView.builder(
          itemCount: testBooks.length,
          itemBuilder: (context, index) {
            final book = testBooks[index];
            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  width: 50,
                  height: 70,
                  decoration: BoxDecoration(
                    color: book.isCompleted
                        ? Colors.green[100]
                        : Colors.orange[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: book.isCompleted ? Colors.green : Colors.orange,
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    book.isCompleted ? Icons.check_circle : Icons.schedule,
                    color: book.isCompleted ? Colors.green : Colors.orange,
                    size: 30,
                  ),
                ),
                title: Text(
                  book.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text(
                      '저자: ${book.author}',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '페이지: ${book.totalPages}쪽',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    if (!book.isCompleted) ...[
                      const SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: book.progressValue,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                        minHeight: 4,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '진행률: ${book.readingProgress.toStringAsFixed(1)}%',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                    if (book.rating != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '평점: ${book.ratingStars}',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: book.isCompleted ? Colors.green : Colors.orange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        book.isCompleted ? '완독' : '읽는 중',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  _navigateToBookDetail(context, book);
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // 새 책 추가 기능 (나중에 구현)
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('새 책 추가 기능은 곧 추가될 예정입니다!')),
          );
        },
        backgroundColor: Colors.blue[700],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _navigateToBookDetail(BuildContext context, Book book) {
    // 로딩 인디케이터와 함께 페이지 전환
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
          ),
        );
      },
    );

    // 짧은 지연으로 자연스러운 로딩 효과
    Future.delayed(const Duration(milliseconds: 500), () {
      Navigator.of(context).pop(); // 로딩 다이얼로그 닫기

      Navigator.of(context).push(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              BookDetailScreen(book: book),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(1.0, 0.0);
            const end = Offset.zero;
            const curve = Curves.ease;

            var tween = Tween(
              begin: begin,
              end: end,
            ).chain(CurveTween(curve: curve));

            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 300),
        ),
      );
    });
  }

  void _showBookDetails(BuildContext context, Book book) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(book.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDetailRow('저자', book.author),
                if (book.publisher != null)
                  _buildDetailRow('출판사', book.publisher!),
                _buildDetailRow('총 페이지', '${book.totalPages}쪽'),
                _buildDetailRow('읽기 시작일', _formatDate(book.readStartDate)),
                if (book.readEndDate != null)
                  _buildDetailRow('읽기 완료일', _formatDate(book.readEndDate!)),
                _buildDetailRow('읽은 기간', '${book.getReadingDays()}일'),
                if (book.rating != null)
                  _buildDetailRow('평점', book.ratingStars),
                _buildDetailRow('상태', book.isCompleted ? '완독' : '읽는 중'),
                if (book.description != null) ...[
                  const SizedBox(height: 12),
                  const Text(
                    '설명:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(book.description!),
                ],
                if (book.review != null) ...[
                  const SizedBox(height: 12),
                  const Text(
                    '리뷰:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(book.review!),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('닫기'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}년 ${date.month}월 ${date.day}일';
  }
}

import 'package:flutter/material.dart';
import '../models/book.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;

  const BookDetailScreen({Key? key, required this.book}) : super(key: key);

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen>
    with TickerProviderStateMixin {
  late Book _currentBook;
  late AnimationController _progressAnimationController;
  late Animation<double> _progressAnimation;
  late AnimationController _fadeAnimationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _currentBook = widget.book;

    // 진행률 애니메이션 컨트롤러
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _progressAnimation =
        Tween<double>(begin: 0.0, end: _currentBook.progressValue).animate(
          CurvedAnimation(
            parent: _progressAnimationController,
            curve: Curves.easeInOut,
          ),
        );

    // 페이드 애니메이션 컨트롤러
    _fadeAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeAnimationController, curve: Curves.easeIn),
    );

    // 애니메이션 시작
    _fadeAnimationController.forward();
    _progressAnimationController.forward();
  }

  @override
  void dispose() {
    _progressAnimationController.dispose();
    _fadeAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildProgressSection(),
                    const SizedBox(height: 20),
                    _buildReadingActions(),
                    const SizedBox(height: 20),
                    _buildBookInfoCard(),
                    const SizedBox(height: 16),
                    _buildReadingStatsCard(),
                    if (_currentBook.review != null) ...[
                      const SizedBox(height: 16),
                      _buildReviewCard(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: Colors.blue[700],
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          _currentBook.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                offset: Offset(1, 1),
                blurRadius: 3,
                color: Colors.black26,
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue[800]!, Colors.blue[600]!],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                60,
              ), // 하단 패딩을 늘려서 타이틀 공간 확보
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 70,
                      height: 90,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.book,
                        size: 45,
                        color: Colors.blue[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _currentBook.author,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '독서 진행률',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _currentBook.isCompleted
                        ? Colors.green
                        : Colors.blue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _currentBook.isCompleted ? '완독' : '읽는 중',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, child) {
                return Column(
                  children: [
                    LinearProgressIndicator(
                      value: _progressAnimation.value,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _currentBook.isCompleted ? Colors.green : Colors.blue,
                      ),
                      minHeight: 8,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${(_progressAnimation.value * 100).toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: _currentBook.isCompleted
                            ? Colors.green
                            : Colors.blue,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildProgressInfo(
                  '현재 페이지',
                  '${_currentBook.currentPage}',
                  Icons.bookmark,
                ),
                _buildProgressInfo(
                  '남은 페이지',
                  '${_currentBook.remainingPages}',
                  Icons.schedule,
                ),
                _buildProgressInfo(
                  '총 페이지',
                  '${_currentBook.totalPages}',
                  Icons.book,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.grey[600], size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildReadingActions() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '독서 관리',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _showUpdatePageDialog,
                    icon: const Icon(Icons.edit),
                    label: const Text('페이지 업데이트'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _currentBook.isCompleted
                        ? null
                        : _markAsCompleted,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('완독 표시'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (!_currentBook.isCompleted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _showAddReviewDialog,
                  icon: const Icon(Icons.rate_review),
                  label: const Text('리뷰 작성/수정'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '도서 정보',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('제목', _currentBook.title),
            _buildInfoRow('저자', _currentBook.author),
            if (_currentBook.publisher != null)
              _buildInfoRow('출판사', _currentBook.publisher!),
            if (_currentBook.isbn != null)
              _buildInfoRow('ISBN', _currentBook.isbn!),
            _buildInfoRow('총 페이지', '${_currentBook.totalPages}쪽'),
            if (_currentBook.description != null) ...[
              const SizedBox(height: 16),
              const Text(
                '설명',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                _currentBook.description!,
                style: TextStyle(color: Colors.grey[700], height: 1.5),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReadingStatsCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '독서 통계',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('독서 시작일', _formatDate(_currentBook.readStartDate)),
            if (_currentBook.readEndDate != null)
              _buildInfoRow('완독일', _formatDate(_currentBook.readEndDate!)),
            _buildInfoRow('독서 기간', '${_currentBook.getReadingDays()}일'),
            if (_currentBook.rating != null)
              _buildInfoRow('평점', _currentBook.ratingStars),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '나의 리뷰',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Text(
                _currentBook.review!,
                style: TextStyle(color: Colors.grey[800], height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
        ],
      ),
    );
  }

  void _showUpdatePageDialog() {
    final TextEditingController pageController = TextEditingController(
      text: _currentBook.currentPage.toString(),
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('현재 페이지 업데이트'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('총 ${_currentBook.totalPages}페이지 중'),
              const SizedBox(height: 16),
              TextField(
                controller: pageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: '현재 페이지',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                final newPage = int.tryParse(pageController.text) ?? 0;
                if (newPage >= 0 && newPage <= _currentBook.totalPages) {
                  setState(() {
                    _currentBook = _currentBook.updateCurrentPage(newPage);
                    _progressAnimation =
                        Tween<double>(
                          begin: _progressAnimation.value,
                          end: _currentBook.progressValue,
                        ).animate(
                          CurvedAnimation(
                            parent: _progressAnimationController,
                            curve: Curves.easeInOut,
                          ),
                        );
                    _progressAnimationController.reset();
                    _progressAnimationController.forward();
                  });
                  Navigator.of(context).pop();
                }
              },
              child: const Text('업데이트'),
            ),
          ],
        );
      },
    );
  }

  void _markAsCompleted() {
    setState(() {
      _currentBook = _currentBook.markAsCompleted(
        endDate: DateTime.now(),
        rating: _currentBook.rating,
        review: _currentBook.review,
      );
      _progressAnimation =
          Tween<double>(begin: _progressAnimation.value, end: 1.0).animate(
            CurvedAnimation(
              parent: _progressAnimationController,
              curve: Curves.easeInOut,
            ),
          );
      _progressAnimationController.reset();
      _progressAnimationController.forward();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('축하합니다! 완독을 달성했습니다! 🎉'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showAddReviewDialog() {
    final TextEditingController reviewController = TextEditingController(
      text: _currentBook.review ?? '',
    );
    double currentRating = _currentBook.rating ?? 3.0;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('리뷰 작성'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('평점'),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        onPressed: () {
                          setDialogState(() {
                            currentRating = (index + 1).toDouble();
                          });
                        },
                        icon: Icon(
                          index < currentRating
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 30,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: reviewController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: '리뷰',
                      border: OutlineInputBorder(),
                      hintText: '이 책에 대한 생각을 남겨보세요...',
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('취소'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _currentBook = Book(
                        id: _currentBook.id,
                        title: _currentBook.title,
                        author: _currentBook.author,
                        isbn: _currentBook.isbn,
                        publisher: _currentBook.publisher,
                        publishedDate: _currentBook.publishedDate,
                        description: _currentBook.description,
                        coverImageUrl: _currentBook.coverImageUrl,
                        totalPages: _currentBook.totalPages,
                        currentPage: _currentBook.currentPage,
                        readStartDate: _currentBook.readStartDate,
                        readEndDate: _currentBook.readEndDate,
                        rating: currentRating,
                        review: reviewController.text.trim().isEmpty
                            ? null
                            : reviewController.text.trim(),
                        isCompleted: _currentBook.isCompleted,
                      );
                    });
                    Navigator.of(context).pop();
                  },
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}년 ${date.month}월 ${date.day}일';
  }
}

import 'dart:async';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../models/course_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/course_service.dart';
import '../widgets/course_card.dart';
import 'cart_screen.dart';
import 'course_detail_screen.dart';
import 'login_screen.dart';

// ===============================================================
// MÀN HÌNH KHÓA HỌC (CourseListScreen) — RESPONSIVE MOBILE & CHROME
// - Lấy danh sách & tìm kiếm khóa học thật từ GET /api/courses
// - Đồng bộ trạng thái đã đăng ký thật từ GET /api/my-courses (nếu là USER)
// - Có đủ trạng thái Loading, Error (nút Thử lại), Empty; KHÔNG fallback SampleData
// - Điện thoại (< 700px): 2 cột | Tablet: 3 cột | Chrome (>= 1050px): 4 cột
// ===============================================================
class CourseListScreen extends StatefulWidget {
  final VoidCallback? onDataChanged;
  final VoidCallback? onOpenProfile;

  const CourseListScreen({
    super.key,
    this.onDataChanged,
    this.onOpenProfile,
  });

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _keyword = '';
  String _activeTopic = 'all';

  List<String> _topics = [];
  List<CourseModel> _courses = [];
  Set<int> _enrolledIds = {};
  Set<int> _cartCourseIds = {};
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData(loadTopics: true);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData({
    bool refreshEnrolled = true,
    bool loadTopics = false,
  }) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (loadTopics || _topics.isEmpty) {
        try {
          final fetchedTopics = await CourseService.instance.getTopics();
          if (mounted) {
            _topics = fetchedTopics;
          }
        } catch (_) {
          // Không chặn tải khóa học nếu API topics tạm lỗi
        }
      }

      final courses = await CourseService.instance.getCourses(
        search: _keyword,
        topic: _activeTopic == 'all' ? null : _activeTopic,
      );
      Set<int> enrolledIds = _enrolledIds;
      Set<int> cartCourseIds = _cartCourseIds;

      final currentUser = SampleData.currentUser;
      if (refreshEnrolled &&
          ApiClient.hasToken &&
          currentUser != null &&
          !currentUser.isAdmin) {
        try {
          final myCourses = await CourseService.instance.getMyCourses();
          enrolledIds = myCourses.map((c) => c.id).toSet();
          final cartItems = await CartService.instance.getCart();
          cartCourseIds = cartItems.map((c) => c.id).toSet();
        } on ApiException catch (e) {
          if (e.statusCode == 401 && mounted) {
            _redirectToLogin();
            return;
          }
          // Giữ nguyên danh sách khóa công khai nếu lỗi phụ khi tải trạng thái đã đăng ký / giỏ
        }
      }

      if (!mounted) return;
      setState(() {
        _courses = courses;
        _enrolledIds = enrolledIds;
        _cartCourseIds = cartCourseIds;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _courses = [];
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _courses = [];
        _errorMessage = AppSettings.tr(
          'Không thể tải danh sách khóa học.',
          'Failed to load courses.',
        );
        _isLoading = false;
      });
    }
  }

  void _redirectToLogin() {
    AuthService.instance.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
    showAppSnackBar(
      context,
      AppSettings.tr(
        'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
        'Session expired. Please sign in again.',
      ),
      backgroundColor: AppColors.of(context).danger,
    );
  }

  void _onSearchChanged(String value) {
    setState(() => _keyword = value);
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        _loadData(refreshEnrolled: false);
      }
    });
  }

  void _setTopicFilter(String topic) {
    final nextTopic =
        (_activeTopic.toLowerCase() == topic.toLowerCase() && topic != 'all')
            ? 'all'
            : topic;
    setState(() {
      _activeTopic = nextTopic;
    });
    _loadData(refreshEnrolled: false);
  }

  void _resetFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _keyword = '';
      _activeTopic = 'all';
    });
    _loadData(refreshEnrolled: false);
  }

  Future<void> _openCourseDetail(CourseModel course) async {
    final selectedTopic = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailScreen(course: course),
      ),
    );
    if (!mounted) return;
    if (selectedTopic != null && selectedTopic.isNotEmpty) {
      setState(() {
        _activeTopic = selectedTopic;
      });
    }
    await _loadData();
    widget.onDataChanged?.call();
  }

  Future<void> _openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartScreen()),
    );
    if (!mounted) return;
    await _loadData();
    widget.onDataChanged?.call();
  }

  Future<void> _handleCartTap(CourseModel course) async {
    if (_enrolledIds.contains(course.id)) {
      _openCourseDetail(course);
      return;
    }
    if (_cartCourseIds.contains(course.id)) {
      _openCart();
      return;
    }
    if (!ApiClient.hasToken || SampleData.currentUser == null) {
      _redirectToLogin();
      return;
    }
    try {
      await CartService.instance.addToCart(course.id);
      if (!mounted) return;
      setState(() => _cartCourseIds.add(course.id));
      widget.onDataChanged?.call();
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đã thêm "${course.title}" vào giỏ hàng',
          'Added "${course.title}" to cart',
        ),
        backgroundColor: AppColors.of(context).success,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      if (e.statusCode == 409) {
        setState(() => _cartCourseIds.add(course.id));
      }
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final filteredCourses = _courses;
    final user = SampleData.currentUser;
    final enrolledCount = _enrolledIds.length;
    final cartCount = _cartCourseIds.length;

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(isDark),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final screenWidth = constraints.maxWidth;
            final isWide = screenWidth >= 700;
            final horizontalPad = isWide ? 24.0 : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPad,
                vertical: isWide ? 20 : 14,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ===============================
                      // HEADER: AVATAR TRÁI + TÊN | ICON GIỎ HÀNG + BADGE PHẢI
                      // ===============================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: widget.onOpenProfile,
                              borderRadius: BorderRadius.circular(12),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Container(
                                      width: isWide ? 48 : 42,
                                      height: isWide ? 48 : 42,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySoftOf(isDark),
                                        shape: BoxShape.circle,
                                      ),
                                      child: user != null
                                          ? Text(
                                              user.initial,
                                              style: TextStyle(
                                                fontSize: isWide ? 18 : 16,
                                                fontWeight: FontWeight.w800,
                                                color:
                                                    AppColors.primaryOf(isDark),
                                              ),
                                            )
                                          : Icon(
                                              Icons.person_outline,
                                              size: isWide ? 24 : 21,
                                              color:
                                                  AppColors.primaryOf(isDark),
                                            ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            AppSettings.tr(
                                              'Xin chào,',
                                              'Hello,',
                                            ),
                                            style: TextStyle(
                                              fontSize: isWide ? 13 : 12,
                                              color:
                                                  AppColors.textMutedOf(isDark),
                                            ),
                                          ),
                                          Text(
                                            user?.fullName ??
                                                AppSettings.tr(
                                                  'Học viên Slearning',
                                                  'Slearning learner',
                                                ),
                                            style: TextStyle(
                                              fontSize: isWide ? 20 : 17,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.textPrimaryOf(
                                                isDark,
                                              ),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: _openCart,
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    Icons.shopping_cart_outlined,
                                    size: isWide ? 28 : 25,
                                    color: AppColors.textPrimaryOf(isDark),
                                  ),
                                  if (cartCount > 0)
                                    Positioned(
                                      top: -5,
                                      right: -6,
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minWidth: 19,
                                          minHeight: 19,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryOf(isDark),
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          '$cartCount',
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isWide ? 18 : 14),

                      // ===============================
                      // BANNER TÍM ĐƠN SẮC (KHÔNG GRADIENT)
                      // ===============================
                      Container(
                        width: double.infinity,
                        clipBehavior: Clip.antiAlias,
                        decoration: BoxDecoration(
                          color: AppColors.primaryOf(isDark),
                          borderRadius:
                              BorderRadius.circular(AppStyles.radiusBanner),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -28,
                              bottom: -28,
                              child: Container(
                                width: isWide ? 140 : 96,
                                height: isWide ? 140 : 96,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryDarkOf(isDark),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.all(isWide ? 24 : 18),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryDarkOf(isDark),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      AppSettings.tr(
                                        'LỘ TRÌNH HỌC TẬP',
                                        'LEARNING PATH',
                                      ),
                                      style: TextStyle(
                                        fontSize: isWide ? 12 : 10.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.4,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: isWide ? 12 : 8),
                                  Text(
                                    AppSettings.tr(
                                      'Xây nền tảng vững chắc mỗi ngày',
                                      'Build strong skills every day',
                                    ),
                                    style: TextStyle(
                                      fontSize: isWide ? 24 : 17,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.3,
                                    ),
                                  ),
                                  SizedBox(height: isWide ? 14 : 10),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 6,
                                    children: [
                                      _buildBannerPill(
                                        '${_courses.length} ${AppSettings.tr('khóa học', 'courses')}',
                                        isDark,
                                        isWide,
                                      ),
                                      _buildBannerPill(
                                        '$enrolledCount ${AppSettings.tr('đã đăng ký', 'enrolled')}',
                                        isDark,
                                        isWide,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: isWide ? 20 : 14),

                      // ===============================
                      // Ô TÌM KIẾM & 1 HÀNG CHIP LỌC TAG
                      // ===============================
                      SizedBox(
                        height: isWide ? 50 : 46,
                        child: TextField(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          style: TextStyle(
                            fontSize: isWide ? 15 : 14,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                          decoration: InputDecoration(
                            hintText: AppSettings.tr(
                              'Tìm khóa học, chủ đề...',
                              'Search courses, topics...',
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              size: isWide ? 22 : 20,
                              color: AppColors.textMutedOf(isDark),
                            ),
                            suffixIcon: _keyword.isNotEmpty
                                ? IconButton(
                                    tooltip:
                                        AppSettings.tr('Xóa từ khóa', 'Clear'),
                                    onPressed: () {
                                      _searchDebounce?.cancel();
                                      _searchController.clear();
                                      setState(() => _keyword = '');
                                      _loadData(refreshEnrolled: false);
                                    },
                                    icon: Icon(
                                      Icons.close,
                                      size: 20,
                                      color: AppColors.textMutedOf(isDark),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      SizedBox(height: isWide ? 14 : 12),

                      SizedBox(
                        height: isWide ? 40 : 36,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _buildFilterChip(
                              id: 'all',
                              label: AppSettings.tr('Tất cả', 'All'),
                              isDark: isDark,
                              isWide: isWide,
                            ),
                            for (final topic in _topics)
                              _buildFilterChip(
                                id: topic,
                                label: topic,
                                isDark: isDark,
                                isWide: isWide,
                              ),
                          ],
                        ),
                      ),
                      SizedBox(height: isWide ? 20 : 14),

                      // Tiêu đề khu vực danh sách
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              _activeTopic == 'all'
                                  ? AppSettings.tr(
                                      'Danh sách khóa học',
                                      'All courses',
                                    )
                                  : _activeTopic,
                              style: TextStyle(
                                fontSize: isWide ? 20 : 16.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimaryOf(isDark),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (_activeTopic != 'all') ...[
                            const SizedBox(width: 8),
                            InkWell(
                              onTap: () => _setTopicFilter('all'),
                              borderRadius: BorderRadius.circular(6),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                child: Text(
                                  AppSettings.tr('Bỏ lọc', 'Clear'),
                                  style: TextStyle(
                                    fontSize: isWide ? 13 : 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryOf(isDark),
                                  ),
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          Text(
                            '${filteredCourses.length} ${AppSettings.tr('khóa học', 'courses')}',
                            style: TextStyle(
                              fontSize: isWide ? 14 : 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMutedOf(isDark),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: isWide ? 14 : 12),

                      // ===============================
                      // LƯỚI KHÓA HỌC RESPONSIVE (Loading / Error / Empty / Grid)
                      // ===============================
                      if (_isLoading)
                        Container(
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceOf(isDark),
                            border: Border.all(
                              color: AppColors.borderOf(isDark),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              CircularProgressIndicator(
                                color: AppColors.primaryOf(isDark),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                AppSettings.tr(
                                  'Đang tải danh sách khóa học...',
                                  'Loading courses...',
                                ),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondaryOf(isDark),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (_errorMessage != null)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceOf(isDark),
                            border: Border.all(
                              color: AppColors.borderOf(isDark),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.cloud_off_outlined,
                                size: 48,
                                color: AppColors.dangerOf(isDark),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                AppSettings.tr(
                                  'Không tải được khóa học',
                                  'Failed to load courses',
                                ),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textSecondaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 44,
                                child: ElevatedButton.icon(
                                  onPressed: () => _loadData(),
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: Text(
                                    AppSettings.tr('Thử lại', 'Retry'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else if (filteredCourses.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceOf(isDark),
                            border: Border.all(
                              color: AppColors.borderOf(isDark),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off_rounded,
                                size: 48,
                                color: AppColors.textMutedOf(isDark),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                AppSettings.tr(
                                  'Không tìm thấy khóa học',
                                  'No courses found',
                                ),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppSettings.tr(
                                  'Hãy thử từ khóa hoặc bỏ bộ lọc đang chọn.',
                                  'Try another keyword or clear active filters.',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textSecondaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 44,
                                child: OutlinedButton(
                                  onPressed: _resetFilters,
                                  child: Text(
                                    AppSettings.tr(
                                      'Xóa bộ lọc',
                                      'Clear filters',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        // Bọc GridView bằng LayoutBuilder để tính chính xác chiều cao thẻ 2 cột
                        LayoutBuilder(
                          builder: (context, gridConstraints) {
                            // Khoảng cách giữa 2 cột là 12px
                            const gridSpacing = 12.0;
                            // Chiều rộng 1 cột trong lưới 2 cột
                            final cardWidth =
                                (gridConstraints.maxWidth - gridSpacing) / 2;
                            // Chiều cao ảnh bìa theo tỷ lệ chữ nhật 16:10
                            final imageHeight = cardWidth * 10 / 16;
                            // Nhân nhẹ phần nội dung theo cỡ chữ trong Cài đặt để tránh tràn chữ
                            final textScale =
                                MediaQuery.textScalerOf(context).scale(1.0);
                            final contentHeight =
                                textScale > 1.0 ? 210 * textScale : 210.0;
                            // Tổng chiều cao thẻ ôm sát nội dung, 2 thẻ cùng hàng bằng nhau
                            final mainAxisExtent = imageHeight + contentHeight;

                            return GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: filteredCourses.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: gridSpacing,
                                mainAxisSpacing: gridSpacing,
                                mainAxisExtent: mainAxisExtent,
                              ),
                              itemBuilder: (context, index) {
                                final course = filteredCourses[index];
                                return CourseCard(
                                  course: course,
                                  lessonCount: course.totalLessons,
                                  isEnrolled: _enrolledIds.contains(course.id),
                                  isInCart: _cartCourseIds.contains(course.id),
                                  activeTag: _activeTopic,
                                  isWide: isWide,
                                  imageHeight: imageHeight,
                                  imageAspectRatio: 16 / 10,
                                  borderRadius: 0,
                                  onTap: () => _openCourseDetail(course),
                                  onTagTap: _setTopicFilter,
                                  onCartTap: () => _handleCartTap(course),
                                );
                              },
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBannerPill(String text, bool isDark, bool isWide) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isWide ? 12 : 9,
        vertical: isWide ? 5 : 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryDarkOf(isDark),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isWide ? 13 : 11.5,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildFilterChip({
    required String id,
    required String label,
    required bool isDark,
    required bool isWide,
  }) {
    final isActive = _activeTopic.toLowerCase() == id.toLowerCase();
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => _setTopicFilter(id),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: isWide ? 38 : 34,
          padding: EdgeInsets.symmetric(horizontal: isWide ? 18 : 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primaryOf(isDark)
                : AppColors.surfaceOf(isDark),
            borderRadius: BorderRadius.circular(20),
            border: isActive
                ? null
                : Border.all(
                    color: AppColors.borderOf(isDark),
                    width: 1,
                  ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: isWide ? 13.5 : 12.5,
              fontWeight: FontWeight.w600,
              color: isActive
                  ? Colors.white
                  : AppColors.textSecondaryOf(isDark),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../models/course_model.dart';
import '../models/lesson_model.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/course_service.dart';
import 'cart_screen.dart';
import 'lesson_screen.dart';
import 'login_screen.dart';

// ===============================================================
// MÀN HÌNH CHI TIẾT KHÓA HỌC (CourseDetailScreen)
// - Lấy chi tiết & danh sách bài học thật từ GET /api/courses/<id>
// - Quy trình mới: bấm Đăng ký -> thêm vào giỏ hàng (POST /api/cart) -> mở Giỏ hàng xác nhận
// - Kiểm tra trạng thái đã đăng ký & tiến độ từ GET /api/my-courses
// - Ảnh bìa vuông góc 16:10 (BoxFit.cover, không bo tròn)
// ===============================================================
class CourseDetailScreen extends StatefulWidget {
  final CourseModel course;
  final bool isAdminPreview;

  const CourseDetailScreen({
    super.key,
    required this.course,
    this.isAdminPreview = false,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
  late CourseModel _course;
  List<LessonModel> _lessons = [];
  bool _isEnrolled = false;
  bool _inCart = false;
  int _completedCount = 0;

  bool _isLoading = true;
  bool _isEnrolling = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _course = widget.course;
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final detail = await CourseService.instance.getCourseDetail(_course.id);
      bool enrolled = false;
      bool inCart = false;
      int completed = 0;

      final currentUser = SampleData.currentUser;
      if (!widget.isAdminPreview &&
          ApiClient.hasToken &&
          currentUser != null &&
          !currentUser.isAdmin) {
        try {
          final myCourses = await CourseService.instance.getMyCourses();
          for (final item in myCourses) {
            if (item.id == detail.course.id) {
              enrolled = true;
              completed = item.completedLessons;
              break;
            }
          }
          if (!enrolled) {
            final cartItems = await CartService.instance.getCart();
            inCart = cartItems.any((c) => c.id == detail.course.id);
          }
        } on ApiException catch (e) {
          if (e.statusCode == 401 && mounted) {
            _redirectToLogin();
            return;
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _course = detail.course;
        _lessons = detail.lessons;
        _isEnrolled = enrolled;
        _inCart = inCart;
        _completedCount = completed;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = AppSettings.tr(
          'Không thể tải chi tiết khóa học.',
          'Failed to load course detail.',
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

  // Khung ảnh bìa tỷ lệ 16:10, BoxFit.cover, TUYỆT ĐỐI KHÔNG bo góc
  Widget _buildCoverImage(bool isDark) {
    final theme = AppColors.getCoverTheme(_course.id);
    final imageUrl = _course.thumbnailUrl;

    return AspectRatio(
      // Giữ cố định tỷ lệ ngang đẹp 16:10 (cao hơn chút so với 16:9)
      aspectRatio: 16 / 10,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        // Nền màu đơn vuông góc (không dùng BorderRadius)
        color: theme.backgroundColor,
        alignment: Alignment.center,
        child: (imageUrl != null && imageUrl.isNotEmpty)
            ? Image.network(
                imageUrl,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                errorBuilder: (context, error, stackTrace) {
                  return _buildCoverIcon(theme);
                },
              )
            : _buildCoverIcon(theme),
      ),
    );
  }

  Widget _buildCoverIcon(CourseCoverTheme theme) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      color: theme.accentColor,
      child: Icon(
        theme.icon,
        size: 32,
        color: Colors.white,
      ),
    );
  }

  Future<void> _addToCart({bool openCartAfter = false}) async {
    if (_isEnrolling) return;
    if (!ApiClient.hasToken || SampleData.currentUser == null) {
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Vui lòng đăng nhập để thêm khóa học vào giỏ hàng.',
          'Please sign in to add courses to your cart.',
        ),
        backgroundColor: AppColors.of(context).danger,
      );
      _redirectToLogin();
      return;
    }

    if (_inCart && openCartAfter) {
      await _openCart();
      return;
    }

    setState(() => _isEnrolling = true);

    try {
      await CartService.instance.addToCart(_course.id);
      if (!mounted) return;
      setState(() => _inCart = true);
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đã thêm "${_course.title}" vào giỏ hàng',
          'Added "${_course.title}" to cart',
        ),
        backgroundColor: AppColors.of(context).success,
      );
      if (openCartAfter) {
        await _openCart();
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      if (e.statusCode == 409) {
        if (e.message.toLowerCase().contains('đăng ký')) {
          setState(() => _isEnrolled = true);
        } else {
          setState(() => _inCart = true);
          if (openCartAfter) {
            await _openCart();
            return;
          }
        }
        showAppSnackBar(
          context,
          e.message,
          backgroundColor: AppColors.of(context).primary,
        );
        return;
      }
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isEnrolling = false);
      }
    }
  }

  Future<void> _openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CartScreen()),
    );
    if (!mounted) return;
    await _loadDetail();
  }

  // Quy trình mới: bấm Đăng ký ở trang chi tiết -> thêm vào giỏ hàng -> mở giỏ để xác nhận
  Future<void> _enrollCourseApi() async {
    await _addToCart(openCartAfter: true);
  }

  Future<void> _openLesson(
    LessonModel lesson,
    List<LessonModel> allLessons,
    bool isEnrolled,
  ) async {
    if (!isEnrolled && !widget.isAdminPreview) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final isDark = AppColors.of(context).isDark;
          return AlertDialog(
            title: Text(
              AppSettings.tr('Chưa đăng ký khóa học', 'Not enrolled yet'),
            ),
            content: Text(
              AppSettings.tr(
                'Vui lòng đăng ký khóa học này để mở bài học.',
                'Please enroll in this course to unlock this lesson.',
              ),
              style: TextStyle(color: AppColors.textSecondaryOf(isDark)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(AppSettings.tr('Đóng', 'Close')),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  _enrollCourseApi();
                },
                child: Text(AppSettings.tr('Đăng ký ngay', 'Enroll now')),
              ),
            ],
          );
        },
      );
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => LessonScreen(
          lesson: lesson,
          courseLessons: allLessons,
          courseTitle: _course.title,
          onLessonChanged: () {
            if (mounted) _loadDetail();
          },
        ),
      ),
    );
    if (!mounted) return;
    await _loadDetail();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final lessons = _lessons;
    final isEnrolled = _isEnrolled;
    final inCart = _inCart;
    final completedCount = _completedCount;
    final priceColor = _course.price <= 0
        ? AppColors.successOf(isDark)
        : AppColors.primaryOf(isDark);
    final priceText = _course.price <= 0
        ? AppSettings.tr('Miễn phí', 'Free')
        : _course.formattedPrice;

    LessonModel? nextLesson;
    if (lessons.isNotEmpty) {
      nextLesson = lessons.firstWhere(
        (l) => !l.isCompleted,
        orElse: () => lessons.first,
      );
    }

    return Scaffold(
      // HEADER
      appBar: AppBar(
        title: Text(AppSettings.tr('Chi tiết khóa học', 'Course detail')),
      ),

      // BODY (Responsive maxWidth 920px trên Chrome)
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.primaryOf(isDark),
              ),
            )
          : (_errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.dangerOf(isDark),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(
                                AppSettings.tr('Quay lại', 'Go back'),
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: _loadDetail,
                              icon: const Icon(Icons.refresh, size: 18),
                              label: Text(AppSettings.tr('Thử lại', 'Retry')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          _buildCoverImage(isDark),
          const SizedBox(height: 16),

          // Giá tiền và nhãn Đã đăng ký
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                priceText,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: priceColor,
                ),
              ),
              if (isEnrolled && !widget.isAdminPreview)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.successSoftOf(isDark),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    AppSettings.tr('Đã đăng ký', 'Enrolled'),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.successOf(isDark),
                    ),
                  ),
                ),
            ],
          ),

          // Nhãn chủ đề khóa học (nhấn vào sẽ quay về trang Khóa học và lọc theo chủ đề)
          if (_course.topic != null && _course.topic!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context, _course.topic!),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoftOf(isDark),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.label_outline,
                          size: 13,
                          color: AppColors.primaryOf(isDark),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _course.topic!,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryOf(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ] else if (_course.tags.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _course.tags.map((tagId) {
                return InkWell(
                  onTap: () => Navigator.pop(context, tagId),
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySoftOf(isDark),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.label_outline,
                          size: 13,
                          color: AppColors.primaryOf(isDark),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          SampleData.getTagLabel(tagId),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryOf(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 10),

          // Tên khóa học
          Text(
            _course.title,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimaryOf(isDark),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 14),

          // Hộp thống kê số bài học & hoàn thành
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceOf(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderOf(isDark),
                width: 1,
              ),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 17,
                      color: AppColors.primaryOf(isDark),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${lessons.length} ${AppSettings.tr('bài học', 'lessons')}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryOf(isDark),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check,
                      size: 17,
                      color: AppColors.successOf(isDark),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$completedCount/${lessons.length} ${AppSettings.tr('đã hoàn thành', 'completed')}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryOf(isDark),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Mô tả khóa học
          Text(
            AppSettings.tr('Giới thiệu khóa học', 'About this course'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimaryOf(isDark),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _course.detailedDescription.isNotEmpty
                ? _course.detailedDescription
                : AppSettings.tr(
                    'Chưa có mô tả cho khóa học này.',
                    'No description available for this course.',
                  ),
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondaryOf(isDark),
              height: 1.55,
            ),
          ),
          const SizedBox(height: 22),

          // Danh sách bài học
          Text(
            AppSettings.tr('Nội dung bài học', 'Course lessons'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimaryOf(isDark),
            ),
          ),
          const SizedBox(height: 10),

          if (lessons.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(isDark),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.borderOf(isDark),
                  width: 1,
                ),
              ),
              child: Text(
                AppSettings.tr(
                  'Khóa học này chưa có bài học nào.',
                  'No lessons available yet.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondaryOf(isDark)),
              ),
            )
          else
            for (final lesson in lessons)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  onTap: () => _openLesson(lesson, lessons, isEnrolled),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: CircleAvatar(
                    radius: 16,
                    backgroundColor: lesson.isCompleted
                        ? AppColors.successSoftOf(isDark)
                        : AppColors.primarySoftOf(isDark),
                    child: lesson.isCompleted
                        ? Icon(
                            Icons.check,
                            size: 16,
                            color: AppColors.successOf(isDark),
                          )
                        : Text(
                            '${lesson.lessonOrder}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryOf(isDark),
                            ),
                          ),
                  ),
                  title: Text(
                    lesson.title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimaryOf(isDark),
                    ),
                  ),
                  subtitle: Text(
                    '${AppSettings.tr('Bài', 'Lesson')} ${lesson.lessonOrder}',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textMutedOf(isDark),
                    ),
                  ),
                  trailing: Icon(
                    (isEnrolled || widget.isAdminPreview)
                        ? Icons.chevron_right
                        : Icons.lock_outline,
                    size: 19,
                    color: AppColors.textMutedOf(isDark),
                  ),
                ),
              ),
              ],
            ),
          ),
        ),
      )),

      // ===============================
      // FOOTER (Thanh nút cố định đáy màn hình)
      // ===============================
      bottomNavigationBar: (_isLoading || _errorMessage != null)
          ? null
          : Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(isDark),
          border: Border(
            top: BorderSide(
              color: AppColors.borderOf(isDark),
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: (isEnrolled || widget.isAdminPreview)
              ? SizedBox(
                  height: AppStyles.buttonHeight,
                  child: ElevatedButton(
                    onPressed: nextLesson == null
                        ? null
                        : () => _openLesson(nextLesson!, lessons, isEnrolled),
                    child: Text(
                      widget.isAdminPreview
                          ? AppSettings.tr('Xem bài học mẫu', 'Preview lessons')
                          : AppSettings.tr('Tiếp tục học', 'Continue learning'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                )
              : Row(
                  children: [
                    // Nút Thêm giỏ / Xem giỏ
                    Expanded(
                      child: SizedBox(
                        height: AppStyles.buttonHeight,
                        child: OutlinedButton.icon(
                          onPressed: inCart ? _openCart : _addToCart,
                          icon: Icon(
                            inCart
                                ? Icons.shopping_cart
                                : Icons.add_shopping_cart_outlined,
                            size: 18,
                          ),
                          label: Text(
                            inCart
                                ? AppSettings.tr('Xem giỏ', 'View cart')
                                : AppSettings.tr('Thêm giỏ', 'Add to cart'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Nút Đăng ký khóa học thật qua POST /api/courses/<id>/enroll
                    Expanded(
                      child: SizedBox(
                        height: AppStyles.buttonHeight,
                        child: ElevatedButton(
                          onPressed: _isEnrolling ? null : _enrollCourseApi,
                          child: _isEnrolling
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _course.price <= 0
                                      ? AppSettings.tr(
                                          'Đăng ký ngay',
                                          'Enroll free',
                                        )
                                      : AppSettings.tr('Đăng ký', 'Enroll'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

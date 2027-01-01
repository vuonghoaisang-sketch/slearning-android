import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../models/course_model.dart';
import '../services/auth_service.dart';
import '../services/course_service.dart';
import 'course_detail_screen.dart';
import 'login_screen.dart';

// ===============================================================
// MÀN HÌNH KHÓA HỌC CỦA TÔI (MyCoursesScreen) — RESPONSIVE
// - Lấy danh sách khóa học đã đăng ký thật từ GET /api/my-courses
// - Hiển thị tiến độ thật (total_lessons, completed_lessons, progress_percent)
// - Có đủ Loading, Error (nút Thử lại), Empty state
// - Ảnh bìa dùng AspectRatio 16:9 + BoxFit.cover, KHÔNG bo góc
// ===============================================================
class MyCoursesScreen extends StatefulWidget {
  final VoidCallback? onExploreCourses;
  final VoidCallback? onDataChanged;

  const MyCoursesScreen({
    super.key,
    this.onExploreCourses,
    this.onDataChanged,
  });

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  List<CourseModel> _myCourses = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadMyCourses();
  }

  Future<void> _loadMyCourses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final courses = await CourseService.instance.getMyCourses();
      if (!mounted) return;
      setState(() {
        _myCourses = courses;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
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
        return;
      }
      setState(() {
        _myCourses = [];
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _myCourses = [];
        _errorMessage = AppSettings.tr(
          'Không thể tải danh sách khóa học của bạn.',
          'Failed to load your courses.',
        );
        _isLoading = false;
      });
    }
  }

  Future<void> _openCourseDetail(CourseModel course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseDetailScreen(course: course),
      ),
    );
    if (!mounted) return;
    await _loadMyCourses();
    widget.onDataChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final myCourses = _myCourses;
    final totalDone = myCourses.fold<int>(
      0,
      (sum, course) => sum + course.completedLessons,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(AppSettings.tr('Khóa học của tôi', 'My courses')),
      ),
      body: SafeArea(
        child: _isLoading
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
                            Icons.cloud_off_outlined,
                            size: 48,
                            color: AppColors.dangerOf(isDark),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14.5,
                              color: AppColors.textPrimaryOf(isDark),
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            height: 44,
                            child: ElevatedButton.icon(
                              onPressed: _loadMyCourses,
                              icon: const Icon(Icons.refresh, size: 18),
                              label: Text(AppSettings.tr('Thử lại', 'Retry')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 760;

            return SingleChildScrollView(
              padding: EdgeInsets.all(isWide ? 24 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: myCourses.isEmpty
                      ? Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(top: 32),
                          padding: EdgeInsets.all(isWide ? 40 : 28),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceOf(isDark),
                            border: Border.all(
                              color: AppColors.borderOf(isDark),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Container(
                                width: isWide ? 80 : 68,
                                height: isWide ? 80 : 68,
                                alignment: Alignment.center,
                                color: AppColors.primarySoftOf(isDark),
                                child: Icon(
                                  Icons.video_library_outlined,
                                  size: isWide ? 40 : 34,
                                  color: AppColors.primaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 18),
                              Text(
                                AppSettings.tr(
                                  'Chưa có khóa học nào',
                                  'No courses yet',
                                ),
                                style: TextStyle(
                                  fontSize: isWide ? 20 : 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                AppSettings.tr(
                                  'Hãy khám phá và đăng ký khóa học phù hợp để bắt đầu.',
                                  'Explore and enroll in a course to start learning.',
                                ),
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isWide ? 15 : 13.5,
                                  color: AppColors.textSecondaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 20),
                              SizedBox(
                                height: isWide ? 52 : 48,
                                child: ElevatedButton(
                                  onPressed: widget.onExploreCourses,
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                  ),
                                  child: Text(
                                    AppSettings.tr(
                                      'Khám phá khóa học',
                                      'Explore courses',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Banner tóm tắt tiến độ học tập
                            Container(
                              padding: EdgeInsets.all(isWide ? 20 : 16),
                              margin: EdgeInsets.only(bottom: isWide ? 20 : 16),
                              decoration: BoxDecoration(
                                color: AppColors.primarySoftOf(isDark),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          AppSettings.tr(
                                            'Tiến độ học tập',
                                            'Learning progress',
                                          ),
                                          style: TextStyle(
                                            fontSize: isWide ? 17 : 14.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.primaryOf(isDark),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppSettings.tr(
                                            'Bạn đang theo học ${myCourses.length} khóa học',
                                            'Enrolled in ${myCourses.length} course(s)',
                                          ),
                                          style: TextStyle(
                                            fontSize: isWide ? 14 : 12.5,
                                            color: AppColors.textSecondaryOf(
                                              isDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: isWide ? 14 : 10,
                                      vertical: isWide ? 7 : 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryOf(isDark),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '$totalDone ${AppSettings.tr('bài xong', 'done')}',
                                      style: TextStyle(
                                        fontSize: isWide ? 14 : 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Danh sách khóa học đã đăng ký (2 cột trên Chrome, 1 cột trên mobile)
                            if (isWide)
                              Wrap(
                                spacing: 16,
                                runSpacing: 16,
                                children: myCourses.map((course) {
                                  final cardW =
                                      ((constraints.maxWidth > 1080
                                                  ? 1080.0
                                                  : constraints.maxWidth) -
                                              48 -
                                              16) /
                                          2;
                                  return SizedBox(
                                    width: cardW,
                                    child: _buildMyCourseCard(
                                      course,
                                      isDark,
                                      isWide: true,
                                    ),
                                  );
                                }).toList(),
                              )
                            else
                              for (final course in myCourses)
                                _buildMyCourseCard(
                                  course,
                                  isDark,
                                  isWide: false,
                                ),
                          ],
                        ),
                ),
              ),
            );
          },
        )),
      ),
    );
  }

  Widget _buildMyCourseCard(
    CourseModel course,
    bool isDark, {
    required bool isWide,
  }) {
    final theme = AppColors.getCoverTheme(course.id);
    final totalLessons = course.totalLessons ?? 0;
    final done = course.completedLessons;
    final progress = totalLessons <= 0 ? 0.0 : (done / totalLessons).clamp(0.0, 1.0);
    final percent = course.progressPercent;
    final isFull = totalLessons > 0 && percent == 100;
    final accentColor =
        isFull ? AppColors.successOf(isDark) : AppColors.primaryOf(isDark);
    final url = course.thumbnailUrl;

    return Container(
      margin: EdgeInsets.only(bottom: isWide ? 0 : 14),
      decoration: BoxDecoration(
        // Màu nền card
        color: AppColors.surfaceOf(isDark),
        // Góc vuông đồng nhất với ảnh bìa
        border: Border.all(
          color: AppColors.borderOf(isDark),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _openCourseDetail(course),
          child: Padding(
            padding: EdgeInsets.all(isWide ? 16 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Ảnh bìa ngang 16:10 VUÔNG GÓC (không BorderRadius, cao hơn và cân đối)
                    SizedBox(
                      width: isWide ? 156 : 120,
                      child: AspectRatio(
                        aspectRatio: 16 / 10,
                        child: Container(
                          alignment: Alignment.center,
                          color: theme.backgroundColor,
                          child: (url != null && url.isNotEmpty)
                              ? Image.network(
                                  url,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildRectIcon(theme, isWide);
                                  },
                                )
                              : _buildRectIcon(theme, isWide),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.title,
                            style: TextStyle(
                              fontSize: isWide ? 16 : 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(isDark),
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '$totalLessons ${AppSettings.tr('bài học', 'lessons')}',
                                style: TextStyle(
                                  fontSize: isWide ? 13 : 12,
                                  color: AppColors.textMutedOf(isDark),
                                ),
                              ),
                              for (final tagId in course.tags.take(2))
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySoftOf(isDark),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    SampleData.getTagLabel(tagId),
                                    style: TextStyle(
                                      fontSize: isWide ? 11 : 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryOf(isDark),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(height: 1, color: AppColors.borderOf(isDark)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$percent% ${AppSettings.tr('hoàn thành', 'complete')}',
                      style: TextStyle(
                        fontSize: isWide ? 13 : 12,
                        fontWeight: FontWeight.w700,
                        color: accentColor,
                      ),
                    ),
                    Text(
                      '$done/$totalLessons ${AppSettings.tr('bài', 'lessons')}',
                      style: TextStyle(
                        fontSize: isWide ? 13 : 12,
                        color: AppColors.textMutedOf(isDark),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: isWide ? 10 : 8,
                  backgroundColor: AppColors.progressTrackOf(isDark),
                  color: accentColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRectIcon(CourseCoverTheme theme, bool isWide) {
    final box = isWide ? 42.0 : 36.0;
    return Container(
      width: box,
      height: box,
      alignment: Alignment.center,
      color: theme.accentColor,
      child: Icon(theme.icon, size: isWide ? 24 : 20, color: Colors.white),
    );
  }
}

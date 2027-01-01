import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../models/course_model.dart';
import '../../models/lesson_model.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';
import '../../services/lesson_service.dart';
import '../../widgets/admin/admin_sidebar.dart';
import '../login_screen.dart';

// ===============================================================
// TRANG ADMIN 4: QUẢN LÝ BÀI HỌC THEO KHÓA (AdminLessonManagementScreen)
// - Lấy danh sách khóa học thật từ GET /api/admin/courses
// - Lấy danh sách bài học thật từ GET /api/admin/courses/<id>/lessons
// - Thêm / Sửa / Đổi vị trí / Xóa bài học trực tiếp trong PostgreSQL
// ===============================================================
class AdminLessonManagementScreen extends StatefulWidget {
  final int? initialCourseId;

  const AdminLessonManagementScreen({
    super.key,
    this.initialCourseId,
  });

  @override
  State<AdminLessonManagementScreen> createState() =>
      _AdminLessonManagementScreenState();
}

class _AdminLessonManagementScreenState
    extends State<AdminLessonManagementScreen> {
  List<CourseModel> _courses = [];
  List<LessonModel> _lessons = [];
  int? _selectedCourseId;

  bool _isLoadingCourses = true;
  bool _isLoadingLessons = false;
  bool _isMutating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCoursesAndLessons();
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

  Future<void> _loadCoursesAndLessons() async {
    setState(() {
      _isLoadingCourses = true;
      _errorMessage = null;
    });

    try {
      final fetchedCourses = await CourseService.instance.getAdminCourses();
      if (!mounted) return;

      int? targetId = _selectedCourseId ?? widget.initialCourseId;
      if (fetchedCourses.isEmpty) {
        targetId = null;
      } else if (targetId == null ||
          !fetchedCourses.any((c) => c.id == targetId)) {
        targetId = fetchedCourses.first.id;
      }

      setState(() {
        _courses = fetchedCourses;
        _selectedCourseId = targetId;
        _isLoadingCourses = false;
      });

      if (targetId != null) {
        await _loadLessons(targetId);
      } else {
        setState(() => _lessons = []);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      setState(() {
        _courses = [];
        _lessons = [];
        _errorMessage = e.message;
        _isLoadingCourses = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _courses = [];
        _lessons = [];
        _errorMessage = AppSettings.tr(
          'Không thể tải danh sách khóa học.',
          'Failed to load courses.',
        );
        _isLoadingCourses = false;
      });
    }
  }

  Future<void> _loadLessons(int courseId) async {
    setState(() {
      _isLoadingLessons = true;
      _errorMessage = null;
    });

    try {
      final fetchedLessons =
          await LessonService.instance.getAdminLessons(courseId);
      if (!mounted) return;
      // Bỏ qua kết quả cũ nếu người dùng đã chọn sang khóa khác trong lúc đang tải
      if (_selectedCourseId != courseId) return;

      setState(() {
        _lessons = fetchedLessons;
        // Đồng bộ lại số bài học trên dropdown cho khóa hiện tại
        _courses = _courses
            .map(
              (c) => c.id == courseId
                  ? c.copyWith(totalLessons: fetchedLessons.length)
                  : c,
            )
            .toList();
        _isLoadingLessons = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      setState(() {
        _lessons = [];
        _errorMessage = e.message;
        _isLoadingLessons = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _lessons = [];
        _errorMessage = AppSettings.tr(
          'Không thể tải danh sách bài học.',
          'Failed to load lessons.',
        );
        _isLoadingLessons = false;
      });
    }
  }

  CourseModel? _getCurrentCourse() {
    if (_courses.isEmpty) return null;
    for (final c in _courses) {
      if (c.id == _selectedCourseId) return c;
    }
    return _courses.first;
  }

  Future<void> _openLessonFormDialog(
    CourseModel course, {
    LessonModel? existing,
  }) async {
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => _LessonFormDialog(
        course: course,
        existing: existing,
      ),
    );

    if (!mounted) return;
    if (result == 'unauthorized') {
      _redirectToLogin();
      return;
    }

    if (result == 'saved') {
      showAppSnackBar(
        context,
        existing == null
            ? AppSettings.tr('Đã thêm bài học mới', 'Lesson added')
            : AppSettings.tr('Đã cập nhật bài học', 'Lesson updated'),
        backgroundColor: AppColors.of(context).success,
      );
      await _loadLessons(course.id);
    }
  }

  Future<void> _moveLesson(
    CourseModel course,
    LessonModel lesson,
    int targetPosition,
  ) async {
    if (_isMutating) return;
    setState(() => _isMutating = true);
    try {
      await LessonService.instance.updateAdminLesson(
        lessonId: lesson.id,
        position: targetPosition,
      );
      if (!mounted) return;
      showAppSnackBar(
        context,
        AppSettings.tr('Đã cập nhật thứ tự bài học', 'Lesson order updated'),
      );
      await _loadLessons(course.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _confirmDeleteLesson(
    CourseModel course,
    LessonModel lesson,
  ) async {
    if (_isMutating) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppSettings.tr('Xóa bài học?', 'Delete lesson?')),
          content: Text(
            AppSettings.tr(
              'Bạn có chắc muốn xóa bài học "${lesson.title}" khỏi khóa học này?',
              'Are you sure you want to delete "${lesson.title}" from this course?',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppSettings.tr('Hủy', 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.of(context).danger,
                foregroundColor: Colors.white,
              ),
              child: Text(AppSettings.tr('Xóa', 'Delete')),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isMutating = true);
    try {
      await LessonService.instance.deleteAdminLesson(lesson.id);
      if (!mounted) return;
      showAppSnackBar(
        context,
        AppSettings.tr('Đã xóa bài học', 'Lesson deleted'),
        backgroundColor: AppColors.of(context).danger,
      );
      await _loadLessons(course.id);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final course = _getCurrentCourse();
    final lessons = _lessons;
    final withVideoCount = lessons
        .where((l) => l.videoUrl != null && l.videoUrl!.trim().isNotEmpty)
        .length;

    return Scaffold(
      drawer: const AdminSidebar(activeRoute: 'lessons'),

      // HEADER
      appBar: AppBar(
        toolbarHeight: 62,
        leading: Builder(
          builder: (scaffoldContext) => IconButton(
            tooltip: AppSettings.tr('Mở menu', 'Open menu'),
            onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
            icon: Icon(
              Icons.menu,
              size: 25,
              color: AppColors.textPrimaryOf(isDark),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppSettings.tr('Quản lý bài học', 'Lesson Management'),
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimaryOf(isDark),
                height: 1.15,
              ),
            ),
            if (course != null)
              Text(
                course.title,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMutedOf(isDark),
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
        actions: [
          if (course != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SizedBox(
                height: 40,
                child: ElevatedButton.icon(
                  onPressed: () => _openLessonFormDialog(course),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 19),
                  label: Text(
                    AppSettings.tr('Thêm bài', 'Add'),
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),

      // BODY (Responsive maxWidth 1080px trên Chrome)
      body: SafeArea(
        child: _isLoadingCourses
            ? Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryOf(isDark),
                ),
              )
            : (_errorMessage != null && course == null)
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_outlined,
                            size: 46,
                            color: AppColors.dangerOf(isDark),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimaryOf(isDark),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: _loadCoursesAndLessons,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(AppSettings.tr('Thử lại', 'Retry')),
                          ),
                        ],
                      ),
                    ),
                  )
                : (course == null)
                    ? Center(
                        child: Text(
                          AppSettings.tr(
                            'Chưa có khóa học nào',
                            'No courses available',
                          ),
                          style: TextStyle(
                            color: AppColors.textSecondaryOf(isDark),
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1080),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Thẻ chọn khóa học đang quản lý + 2 ô thống kê
                                _buildCourseSelectorCard(
                                  course: course,
                                  totalLessons: lessons.length,
                                  withVideoCount: withVideoCount,
                                  isDark: isDark,
                                ),
                                const SizedBox(height: 14),

                                if (_isLoadingLessons)
                                  Container(
                                    padding: const EdgeInsets.all(36),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceOf(isDark),
                                      borderRadius: BorderRadius.circular(14),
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
                                        const SizedBox(height: 12),
                                        Text(
                                          AppSettings.tr(
                                            'Đang tải danh sách bài học...',
                                            'Loading lessons...',
                                          ),
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            color: AppColors.textSecondaryOf(
                                              isDark,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (_errorMessage != null)
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceOf(isDark),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.borderOf(isDark),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.cloud_off_outlined,
                                          size: 42,
                                          color: AppColors.dangerOf(isDark),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          _errorMessage!,
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            color:
                                                AppColors.textPrimaryOf(isDark),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ElevatedButton.icon(
                                          onPressed: () =>
                                              _loadLessons(course.id),
                                          icon: const Icon(
                                            Icons.refresh,
                                            size: 18,
                                          ),
                                          label: Text(
                                            AppSettings.tr('Thử lại', 'Retry'),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (lessons.isEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceOf(isDark),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.borderOf(isDark),
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.video_library_outlined,
                                          size: 40,
                                          color: AppColors.primaryOf(isDark),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          AppSettings.tr(
                                            'Khóa học chưa có bài học nào',
                                            'No lessons yet',
                                          ),
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color:
                                                AppColors.textPrimaryOf(isDark),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        ElevatedButton(
                                          onPressed: () =>
                                              _openLessonFormDialog(course),
                                          child: Text(
                                            '+ ${AppSettings.tr('Thêm bài học', 'Add lesson')}',
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  for (int i = 0; i < lessons.length; i++)
                                    _buildLessonCard(
                                      course: course,
                                      lesson: lessons[i],
                                      prevPosition: i > 0
                                          ? lessons[i - 1].lessonOrder
                                          : null,
                                      nextPosition: i < lessons.length - 1
                                          ? lessons[i + 1].lessonOrder
                                          : null,
                                      isDark: isDark,
                                    ),
                              ],
                            ),
                          ),
                        ),
                      ),
      ),
    );
  }

  Widget _buildCourseSelectorCard({
    required CourseModel course,
    required int totalLessons,
    required int withVideoCount,
    required bool isDark,
  }) {
    final theme = AppColors.getCoverTheme(course.id);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderOf(isDark),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.backgroundColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  theme.icon,
                  size: 24,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppSettings.tr(
                        'KHÓA HỌC ĐANG QUẢN LÝ',
                        'ACTIVE COURSE',
                      ),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                        color: AppColors.textMutedOf(isDark),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceOf(isDark),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderOf(isDark)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: course.id,
                          isExpanded: true,
                          dropdownColor: AppColors.surfaceOf(isDark),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                          items: [
                            for (final c in _courses)
                              DropdownMenuItem(
                                value: c.id,
                                child: Text(
                                  '${c.title} (${c.totalLessons ?? 0})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (val) {
                            if (val != null && val != _selectedCourseId) {
                              setState(() => _selectedCourseId = val);
                              _loadLessons(val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildLessonStat(
                  label: AppSettings.tr('Tổng bài học', 'Total'),
                  value: '$totalLessons',
                  color: AppColors.primaryOf(isDark),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildLessonStat(
                  label: AppSettings.tr('Có video', 'With video'),
                  value: '$withVideoCount',
                  color: AppColors.successOf(isDark),
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLessonStat({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.backgroundOf(isDark),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderOf(isDark)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                color: AppColors.textSecondaryOf(isDark),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonCard({
    required CourseModel course,
    required LessonModel lesson,
    required int? prevPosition,
    required int? nextPosition,
    required bool isDark,
  }) {
    final hasVideo =
        lesson.videoUrl != null && lesson.videoUrl!.trim().isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderOf(isDark), width: 1),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cột số thứ tự + 2 nút đổi thứ tự Lên / Xuống
              Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoftOf(isDark),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      lesson.lessonOrder.toString().padLeft(2, '0'),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryOf(isDark),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildMoveBtn(
                        icon: Icons.keyboard_arrow_up,
                        disabled: prevPosition == null || _isMutating,
                        isDark: isDark,
                        onTap: prevPosition == null
                            ? () {}
                            : () => _moveLesson(course, lesson, prevPosition),
                      ),
                      const SizedBox(width: 4),
                      _buildMoveBtn(
                        icon: Icons.keyboard_arrow_down,
                        disabled: nextPosition == null || _isMutating,
                        isDark: isDark,
                        onTap: nextPosition == null
                            ? () {}
                            : () => _moveLesson(course, lesson, nextPosition),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // Thông tin bài học
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            lesson.title,
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(isDark),
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: hasVideo
                                ? AppColors.successSoftOf(isDark)
                                : AppColors.backgroundOf(isDark),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            hasVideo
                                ? AppSettings.tr('Video', 'Video')
                                : AppSettings.tr('Văn bản', 'Text'),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: hasVideo
                                  ? AppColors.successOf(isDark)
                                  : AppColors.textMutedOf(isDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (lesson.content.trim().isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        lesson.content.replaceAll('\n', ' ').trim(),
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondaryOf(isDark),
                          height: 1.35,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          hasVideo ? Icons.play_circle_outline : Icons.notes,
                          size: 15,
                          color: AppColors.textMutedOf(isDark),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            hasVideo
                                ? lesson.videoUrl!.trim()
                                : AppSettings.tr(
                                    'Bài đọc văn bản',
                                    'Text lesson',
                                  ),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMutedOf(isDark),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.borderOf(isDark)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: _isMutating
                        ? null
                        : () =>
                            _openLessonFormDialog(course, existing: lesson),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primarySoftOf(isDark),
                      foregroundColor: AppColors.primaryOf(isDark),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(
                      AppSettings.tr('Chỉnh sửa', 'Edit'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: _isMutating
                        ? null
                        : () => _confirmDeleteLesson(course, lesson),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.dangerSoftOf(isDark),
                      foregroundColor: AppColors.dangerOf(isDark),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: Text(
                      AppSettings.tr('Xóa bài học', 'Delete'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMoveBtn({
    required IconData icon,
    required bool disabled,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: disabled ? null : onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.backgroundOf(isDark),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.borderOf(isDark)),
        ),
        child: Icon(
          icon,
          size: 19,
          color: disabled
              ? AppColors.borderOf(isDark)
              : AppColors.textPrimaryOf(isDark),
        ),
      ),
    );
  }
}

// Hộp thoại Thêm / Chỉnh sửa bài học tách StatefulWidget riêng
// để Flutter tự dispose các TextEditingController an toàn sau khi đóng dialog.
class _LessonFormDialog extends StatefulWidget {
  final CourseModel course;
  final LessonModel? existing;

  const _LessonFormDialog({
    required this.course,
    this.existing,
  });

  @override
  State<_LessonFormDialog> createState() => _LessonFormDialogState();
}

class _LessonFormDialogState extends State<_LessonFormDialog> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _videoCtrl;
  late final TextEditingController _contentCtrl;

  String? _titleErr;
  String? _contentErr;
  String? _videoErr;
  String? _submitErr;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _videoCtrl = TextEditingController(text: widget.existing?.videoUrl ?? '');
    _contentCtrl = TextEditingController(text: widget.existing?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _videoCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();
    final video = _videoCtrl.text.trim();

    String? tErr;
    String? cErr;
    String? vErr;

    if (title.isEmpty) {
      tErr = AppSettings.tr(
        'Vui lòng nhập tên bài học.',
        'Please enter lesson title.',
      );
    }
    if (content.isEmpty) {
      cErr = AppSettings.tr(
        'Vui lòng nhập nội dung bài học.',
        'Please enter lesson content.',
      );
    }
    if (video.isNotEmpty &&
        !video.startsWith('http://') &&
        !video.startsWith('https://')) {
      vErr = AppSettings.tr(
        'Bắt đầu bằng http(s)://',
        'Start with http(s)://',
      );
    }

    if (tErr != null || cErr != null || vErr != null) {
      setState(() {
        _titleErr = tErr;
        _contentErr = cErr;
        _videoErr = vErr;
        _submitErr = null;
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _submitErr = null;
    });

    try {
      if (widget.existing == null) {
        await LessonService.instance.createAdminLesson(
          courseId: widget.course.id,
          title: title,
          content: content,
          videoUrl: video.isEmpty ? null : video,
        );
      } else {
        await LessonService.instance.updateAdminLesson(
          lessonId: widget.existing!.id,
          title: title,
          content: content,
          videoUrl: video.isEmpty ? null : video,
          updateVideoUrl: true,
        );
      }
      if (mounted) {
        Navigator.pop(context, 'saved');
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        Navigator.pop(context, 'unauthorized');
        return;
      }
      setState(() {
        _isSaving = false;
        _submitErr = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _submitErr = AppSettings.tr(
          'Không thể lưu bài học. Vui lòng thử lại.',
          'Failed to save lesson. Please try again.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;

    return AlertDialog(
      title: Text(
        widget.existing == null
            ? AppSettings.tr('Thêm bài học mới', 'Add new lesson')
            : AppSettings.tr('Chỉnh sửa bài học', 'Edit lesson'),
      ),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 340,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _titleCtrl,
                enabled: !_isSaving,
                decoration: InputDecoration(
                  labelText:
                      '${AppSettings.tr('Tên bài học', 'Lesson title')} *',
                  errorText: _titleErr,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _videoCtrl,
                enabled: !_isSaving,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: AppSettings.tr(
                    'Video URL (YouTube hoặc MP4)',
                    'Video URL (YouTube or MP4)',
                  ),
                  hintText: 'https://www.youtube.com/watch?v=...',
                  errorText: _videoErr,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _contentCtrl,
                enabled: !_isSaving,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText:
                      '${AppSettings.tr('Nội dung bài học', 'Lesson content')} *',
                  errorText: _contentErr,
                ),
              ),
              if (_submitErr != null) ...[
                const SizedBox(height: 10),
                Text(
                  _submitErr!,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.dangerOf(isDark),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSaving ? null : () => Navigator.pop(context),
          child: Text(AppSettings.tr('Hủy', 'Cancel')),
        ),
        ElevatedButton(
          onPressed: _isSaving ? null : _submit,
          child: _isSaving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  widget.existing == null
                      ? AppSettings.tr('Thêm bài học', 'Add lesson')
                      : AppSettings.tr('Lưu thay đổi', 'Save'),
                ),
        ),
      ],
    );
  }
}

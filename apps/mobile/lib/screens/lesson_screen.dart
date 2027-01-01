import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../models/lesson_model.dart';
import '../services/auth_service.dart';
import '../services/lesson_service.dart';
import '../widgets/lesson_video_player/lesson_video_player.dart';
import 'login_screen.dart';

// ===============================================================
// MÀN HÌNH HỌC BÀI (LessonScreen)
// - Lấy nội dung bài học thật từ GET /api/lessons/<id>
// - Đánh dấu hoàn thành thật qua POST /api/lessons/<id>/complete
// - Chỉ hiển thị đường dẫn video_url khi có (không cài package video)
// - 100% màu đơn sắc (KHÔNG Gradient), xử lý đủ Loading / Error / 401 / 403
// ===============================================================
class LessonScreen extends StatefulWidget {
  final LessonModel lesson;
  final List<LessonModel> courseLessons;
  final String? courseTitle;
  final VoidCallback? onLessonChanged;

  const LessonScreen({
    super.key,
    required this.lesson,
    required this.courseLessons,
    this.courseTitle,
    this.onLessonChanged,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  late LessonModel _lesson;
  bool _isLoading = true;
  bool _isCompleting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _lesson = widget.lesson;
    _loadLesson();
  }

  Future<void> _loadLesson() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fetched = await LessonService.instance.getLessonDetail(_lesson.id);
      if (!mounted) return;
      setState(() {
        _lesson = fetched;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = AppSettings.tr(
          'Không thể tải nội dung bài học.',
          'Failed to load lesson content.',
        );
        _isLoading = false;
      });
    }
  }

  Future<void> _markCompleted() async {
    // Nếu bài học đã hoàn thành hoặc đang gửi request thì không gọi API lặp lại
    if (_lesson.isCompleted || _isCompleting) {
      return;
    }

    setState(() => _isCompleting = true);

    try {
      final message = await LessonService.instance.completeLesson(_lesson.id);
      if (!mounted) return;
      setState(() {
        _lesson = _lesson.copyWith(isCompleted: true);
      });
      widget.onLessonChanged?.call();
      showAppSnackBar(
        context,
        message,
        backgroundColor: AppColors.of(context).success,
      );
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
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Không thể cập nhật tiến độ bài học. Vui lòng thử lại.',
          'Failed to update lesson progress. Please try again.',
        ),
        backgroundColor: AppColors.of(context).danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isCompleting = false);
      }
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

  void _goToLesson(LessonModel target) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LessonScreen(
          lesson: target,
          courseLessons: widget.courseLessons,
          courseTitle: widget.courseTitle,
          onLessonChanged: widget.onLessonChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final allLessons = widget.courseLessons;
    final currentIndex = allLessons.indexWhere((l) => l.id == _lesson.id);
    final prevLesson = currentIndex > 0 ? allLessons[currentIndex - 1] : null;
    final nextLesson =
        (currentIndex >= 0 && currentIndex < allLessons.length - 1)
            ? allLessons[currentIndex + 1]
            : null;

    return Scaffold(
      // HEADER
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppSettings.tr('Bài', 'Lesson')} ${_lesson.lessonOrder}',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryOf(isDark),
              ),
            ),
            if (widget.courseTitle != null &&
                widget.courseTitle!.trim().isNotEmpty)
              Text(
                widget.courseTitle!,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textMutedOf(isDark),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
          ],
        ),
      ),

      // BODY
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
                            Icons.lock_outline,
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
                                onPressed: _loadLesson,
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
                        constraints: const BoxConstraints(maxWidth: 960),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Khung phát video bài học (YouTube / MP4) hoặc thông báo không có video
                            LessonVideoPlayer(videoUrl: _lesson.videoUrl),
                            const SizedBox(height: 14),

                            // Thanh chuyển bài trước / tiếp theo (khi có danh sách bài cùng khóa)
                            if (allLessons.length > 1) ...[
                              Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 40,
                                      child: OutlinedButton.icon(
                                        onPressed: prevLesson == null
                                            ? null
                                            : () => _goToLesson(prevLesson),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.surfaceOf(isDark),
                                          foregroundColor:
                                              AppColors.textPrimaryOf(isDark),
                                          side: BorderSide(
                                            color: AppColors.borderOf(isDark),
                                          ),
                                          shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.zero,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.skip_previous,
                                          size: 18,
                                        ),
                                        label: Text(
                                          AppSettings.tr(
                                            'Bài trước',
                                            'Prev lesson',
                                          ),
                                          style:
                                              const TextStyle(fontSize: 12.5),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: SizedBox(
                                      height: 40,
                                      child: OutlinedButton.icon(
                                        onPressed: nextLesson == null
                                            ? null
                                            : () => _goToLesson(nextLesson),
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: nextLesson == null
                                              ? AppColors.surfaceOf(isDark)
                                              : AppColors.primarySoftOf(isDark),
                                          foregroundColor: nextLesson == null
                                              ? AppColors.textMutedOf(isDark)
                                              : AppColors.primaryOf(isDark),
                                          side: BorderSide(
                                            color: nextLesson == null
                                                ? AppColors.borderOf(isDark)
                                                : AppColors.primaryOf(isDark),
                                          ),
                                          shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.zero,
                                          ),
                                        ),
                                        icon: const Icon(
                                          Icons.skip_next,
                                          size: 18,
                                        ),
                                        label: Text(
                                          AppSettings.tr(
                                            'Bài tiếp theo',
                                            'Next lesson',
                                          ),
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Badge trạng thái & thứ tự bài học
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _lesson.isCompleted
                                        ? AppColors.successSoftOf(isDark)
                                        : AppColors.primarySoftOf(isDark),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _lesson.isCompleted
                                        ? AppSettings.tr(
                                            'Hoàn thành',
                                            'Completed',
                                          )
                                        : AppSettings.tr(
                                            'Đang học',
                                            'In progress',
                                          ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: _lesson.isCompleted
                                          ? AppColors.successOf(isDark)
                                          : AppColors.primaryOf(isDark),
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceOf(isDark),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.borderOf(isDark),
                                    ),
                                  ),
                                  child: Text(
                                    '${AppSettings.tr('Thứ tự', 'Order')}: ${_lesson.lessonOrder}',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textSecondaryOf(isDark),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Tiêu đề bài học
                            Text(
                              _lesson.title,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimaryOf(isDark),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Hộp nội dung bài học
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceOf(isDark),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderOf(isDark),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                _lesson.content.trim().isNotEmpty
                                    ? _lesson.content
                                    : AppSettings.tr(
                                        'Bài học này chưa có nội dung.',
                                        'This lesson has no content yet.',
                                      ),
                                style: TextStyle(
                                  fontSize: 14.5,
                                  color: AppColors.textSecondaryOf(isDark),
                                  height: 1.65,
                                ),
                              ),
                            ),

                            // Danh sách các bài học trong khóa (nếu có)
                            if (allLessons.isNotEmpty) ...[
                              const SizedBox(height: 22),
                              Text(
                                AppSettings.tr(
                                  'Danh sách bài học',
                                  'Lesson list',
                                ),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimaryOf(isDark),
                                ),
                              ),
                              const SizedBox(height: 10),
                              for (final item in allLessons)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceOf(isDark),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: item.id == _lesson.id
                                          ? AppColors.primaryOf(isDark)
                                          : AppColors.borderOf(isDark),
                                      width: item.id == _lesson.id ? 2 : 1,
                                    ),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: ListTile(
                                      onTap: item.id == _lesson.id
                                          ? null
                                          : () => _goToLesson(item),
                                      dense: true,
                                      leading: CircleAvatar(
                                        radius: 14,
                                        backgroundColor: (item.id ==
                                                    _lesson.id &&
                                                _lesson.isCompleted)
                                            ? AppColors.successSoftOf(isDark)
                                            : AppColors.primarySoftOf(isDark),
                                        child: (item.id == _lesson.id &&
                                                _lesson.isCompleted)
                                            ? Icon(
                                                Icons.check,
                                                size: 14,
                                                color:
                                                    AppColors.successOf(isDark),
                                              )
                                            : Text(
                                                '${item.lessonOrder}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors.primaryOf(
                                                    isDark,
                                                  ),
                                                ),
                                              ),
                                      ),
                                      title: Text(
                                        item.title,
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color:
                                              AppColors.textPrimaryOf(isDark),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  )),
      ),

      // FOOTER: Nút Đánh dấu hoàn thành cố định dưới đáy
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
                child: SizedBox(
                  height: AppStyles.buttonHeight,
                  child: ElevatedButton(
                    onPressed: (_lesson.isCompleted || _isCompleting)
                        ? null
                        : _markCompleted,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _lesson.isCompleted
                          ? AppColors.successOf(isDark)
                          : AppColors.primaryOf(isDark),
                      disabledBackgroundColor: _lesson.isCompleted
                          ? AppColors.successOf(isDark)
                          : null,
                      disabledForegroundColor:
                          _lesson.isCompleted ? Colors.white : null,
                    ),
                    child: _isCompleting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _lesson.isCompleted
                                ? AppSettings.tr(
                                    'Đã hoàn thành bài học',
                                    'Lesson completed',
                                  )
                                : AppSettings.tr(
                                    'Đánh dấu hoàn thành',
                                    'Mark as complete',
                                  ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
            ),
    );
  }
}

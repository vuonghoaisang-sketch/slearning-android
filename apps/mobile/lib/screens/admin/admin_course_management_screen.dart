import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../data/sample_data.dart';
import '../../models/course_model.dart';
import '../../services/auth_service.dart';
import '../../services/course_service.dart';
import '../../widgets/admin/admin_course_card.dart';
import '../../widgets/admin/admin_sidebar.dart';
import '../course_detail_screen.dart';
import '../course_form_screen.dart';
import '../login_screen.dart';
import 'admin_lesson_management_screen.dart';

// ===============================================================
// TRANG ADMIN 2: QUẢN LÝ KHÓA HỌC (AdminCourseManagementScreen)
// - Lấy danh sách khóa học thật từ PostgreSQL qua GET /api/admin/courses
// - Lọc theo từ khóa, chủ đề (GET /api/courses/topics) & trạng thái xuất bản
// - Thêm / Sửa qua CourseFormScreen (POST / PUT /api/admin/courses)
// - Ẩn / Lưu trữ mềm qua DELETE /api/admin/courses/<id> (status = ARCHIVED)
// ===============================================================
class AdminCourseManagementScreen extends StatefulWidget {
  const AdminCourseManagementScreen({super.key});

  @override
  State<AdminCourseManagementScreen> createState() =>
      _AdminCourseManagementScreenState();
}

class _AdminCourseManagementScreenState
    extends State<AdminCourseManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _topicFilter = 'all';
  String _statusFilter = 'all';

  List<CourseModel> _courses = [];
  List<String> _topics = const [
    'Frontend',
    'Backend',
    'Mobile',
    'Database',
    'Programming',
    'UI/UX',
  ];
  bool _isLoading = true;
  bool _isArchiving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCourses(loadTopics: true);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  Future<void> _loadCourses({bool loadTopics = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (loadTopics) {
        try {
          final fetchedTopics = await CourseService.instance.getTopics();
          if (mounted && fetchedTopics.isNotEmpty) {
            _topics = fetchedTopics;
          }
        } catch (_) {
          // Giữ danh sách 6 chủ đề chuẩn nếu tạm không gọi được /topics
        }
      }

      final fetchedCourses = await CourseService.instance.getAdminCourses();
      if (!mounted) return;
      setState(() {
        _courses = fetchedCourses;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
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
          'Không thể tải danh sách khóa học quản trị.',
          'Failed to load admin courses.',
        );
        _isLoading = false;
      });
    }
  }

  List<CourseModel> _getFilteredCourses() {
    final q = _searchQuery.trim().toLowerCase();
    return _courses.where((c) {
      final topicText = (c.topic ?? '').toLowerCase();
      final matchQ = q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          topicText.contains(q) ||
          c.description.toLowerCase().contains(q);
      final matchTopic = _topicFilter == 'all' ||
          topicText == _topicFilter.toLowerCase();
      final matchStatus = _statusFilter == 'all' || c.status == _statusFilter;
      return matchQ && matchTopic && matchStatus;
    }).toList();
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _topicFilter = 'all';
      _statusFilter = 'all';
    });
  }

  Future<void> _openCourseForm({CourseModel? course}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => CourseFormScreen(course: course),
      ),
    );
    if (saved == true && mounted) {
      await _loadCourses();
    }
  }

  Future<void> _openLessons(CourseModel course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AdminLessonManagementScreen(initialCourseId: course.id),
      ),
    );
    if (!mounted) return;
    await _loadCourses();
  }

  Future<void> _confirmArchiveCourse(CourseModel course) async {
    if (_isArchiving) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppSettings.tr('Ẩn khóa học?', 'Archive course?')),
          content: Text(
            AppSettings.tr(
              'Bạn có chắc muốn ẩn khóa học "${course.title}"? Khóa học sẽ chuyển sang trạng thái Đã lưu trữ (Archived) và không xóa dữ liệu trong cơ sở dữ liệu.',
              'Archive "${course.title}"? Its status will be changed to Archived without deleting database records.',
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
              child: Text(AppSettings.tr('Ẩn khóa học', 'Archive')),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isArchiving = true);
    try {
      await CourseService.instance.archiveAdminCourse(course.id);
      if (!mounted) return;
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đã ẩn khóa học "${course.title}"',
          'Archived "${course.title}"',
        ),
        backgroundColor: AppColors.of(context).success,
      );
      await _loadCourses();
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
          'Không thể ẩn khóa học. Vui lòng thử lại.',
          'Failed to archive course. Please try again.',
        ),
        backgroundColor: AppColors.of(context).danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isArchiving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final filtered = _getFilteredCourses();
    final hasFilter = _searchQuery.trim().isNotEmpty ||
        _topicFilter != 'all' ||
        _statusFilter != 'all';

    final availableTopics = List<String>.from(_topics);
    for (final c in _courses) {
      final t = (c.topic ?? '').trim();
      if (t.isNotEmpty &&
          !availableTopics.any((e) => e.toLowerCase() == t.toLowerCase())) {
        availableTopics.add(t);
      }
    }
    final safeTopicFilter = (_topicFilter == 'all' ||
            availableTopics.contains(_topicFilter))
        ? _topicFilter
        : 'all';

    return Scaffold(
      drawer: const AdminSidebar(activeRoute: 'courses'),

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
              AppSettings.tr('Quản lý khóa học', 'Course Management'),
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimaryOf(isDark),
                height: 1.15,
              ),
            ),
            Text(
              AppSettings.tr(
                'Danh sách, lọc & trạng thái xuất bản',
                'Manage catalog & status',
              ),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w400,
                color: AppColors.textMutedOf(isDark),
                height: 1.2,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SizedBox(
              height: 40,
              child: ElevatedButton.icon(
                onPressed: () => _openCourseForm(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.add, size: 19),
                label: Text(
                  AppSettings.tr('Thêm mới', 'Add'),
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Thanh công cụ tìm kiếm & 2 bộ lọc Dropdown
                  Container(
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
                        SizedBox(
                          height: 48,
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _searchQuery = value),
                            style: TextStyle(
                              fontSize: 14.5,
                              color: AppColors.textPrimaryOf(isDark),
                            ),
                            decoration: InputDecoration(
                              hintText: AppSettings.tr(
                                'Tìm khóa học theo tên, chủ đề...',
                                'Search courses by title, topic...',
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                size: 21,
                                color: AppColors.textMutedOf(isDark),
                              ),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      },
                                      icon: Icon(
                                        Icons.close,
                                        size: 19,
                                        color: AppColors.textMutedOf(isDark),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDropdownBox(
                                value: safeTopicFilter,
                                isDark: isDark,
                                items: [
                                  DropdownMenuItem(
                                    value: 'all',
                                    child: Text(
                                      AppSettings.tr(
                                        'Chủ đề: Tất cả',
                                        'Topic: All',
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  for (final topic in availableTopics)
                                    DropdownMenuItem(
                                      value: topic,
                                      child: Text(
                                        topic,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _topicFilter = val);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildDropdownBox(
                                value: _statusFilter,
                                isDark: isDark,
                                items: [
                                  DropdownMenuItem(
                                    value: 'all',
                                    child: Text(
                                      AppSettings.tr(
                                        'Trạng thái: Tất cả',
                                        'Status: All',
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  for (final st in SampleData.courseStatuses)
                                    DropdownMenuItem(
                                      value: st,
                                      child: Text(
                                        SampleData.getStatusLabel(st),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _statusFilter = val);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        if (hasFilter) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                AppSettings.tr(
                                  'Hiển thị ${filtered.length}/${_courses.length} khóa học',
                                  'Showing ${filtered.length}/${_courses.length} courses',
                                ),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMutedOf(isDark),
                                ),
                              ),
                              TextButton(
                                onPressed: _resetFilters,
                                style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact,
                                ),
                                child: Text(
                                  AppSettings.tr(
                                    'Đặt lại bộ lọc',
                                    'Reset filters',
                                  ),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryOf(isDark),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Bộ đếm danh sách
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          AppSettings.tr('Danh sách khóa học', 'Course catalog'),
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${filtered.length} ${AppSettings.tr('khóa học', 'courses')}',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textMutedOf(isDark),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_isLoading)
                    Container(
                      padding: const EdgeInsets.all(40),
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
                      padding: const EdgeInsets.all(28),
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
                            size: 44,
                            color: AppColors.dangerOf(isDark),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppSettings.tr(
                              'Không tải được danh sách khóa học',
                              'Failed to load courses',
                            ),
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(isDark),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondaryOf(isDark),
                            ),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: () => _loadCourses(),
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(AppSettings.tr('Thử lại', 'Retry')),
                          ),
                        ],
                      ),
                    )
                  else if (filtered.isEmpty)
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
                          Container(
                            width: 48,
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.primarySoftOf(isDark),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.menu_book_outlined,
                              size: 24,
                              color: AppColors.primaryOf(isDark),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppSettings.tr(
                              'Không có khóa học phù hợp',
                              'No matching courses',
                            ),
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(isDark),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppSettings.tr(
                              'Hãy thay đổi từ khóa/bộ lọc hoặc tạo khóa học mới.',
                              'Try adjusting filters or create a new course.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondaryOf(isDark),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              if (hasFilter)
                                OutlinedButton(
                                  onPressed: _resetFilters,
                                  child: Text(
                                    AppSettings.tr('Xóa lọc', 'Clear'),
                                  ),
                                ),
                              ElevatedButton(
                                onPressed: () => _openCourseForm(),
                                child: Text(
                                  '+ ${AppSettings.tr('Thêm khóa học', 'Add course')}',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    )
                  else
                    for (final course in filtered)
                      AdminCourseCard(
                        course: course,
                        lessonCount: course.totalLessons ?? 0,
                        onTapPreview: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CourseDetailScreen(
                                course: course,
                                isAdminPreview: true,
                              ),
                            ),
                          );
                        },
                        onTapLessons: () => _openLessons(course),
                        onTapEdit: () => _openCourseForm(course: course),
                        onTapDelete: () => _confirmArchiveCourse(course),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownBox({
    required String value,
    required bool isDark,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(isDark),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.borderOf(isDark),
          width: 1,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceOf(isDark),
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimaryOf(isDark),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

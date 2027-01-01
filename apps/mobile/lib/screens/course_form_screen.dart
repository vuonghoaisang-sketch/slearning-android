import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../models/course_model.dart';
import '../services/auth_service.dart';
import '../services/course_service.dart';
import '../widgets/admin/admin_sidebar.dart';
import 'admin/admin_lesson_management_screen.dart';
import 'login_screen.dart';

// ===============================================================
// TRANG ADMIN 3: FORM THÊM / CHỈNH SỬA KHÓA HỌC (CourseFormScreen)
// Chia rõ 3 nhóm giống bản HTML:
// 1. Ảnh bìa & xem trước URL Thumbnail
// 2. Thông tin cơ bản (Tên, Mô tả ngắn, Mô tả chi tiết)
// 3. Phân loại, học phí, trạng thái & Tag hiển thị
// ===============================================================
class CourseFormScreen extends StatefulWidget {
  final CourseModel? course; // null là thêm mới, khác null là chỉnh sửa

  const CourseFormScreen({
    super.key,
    this.course,
  });

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _shortDescController = TextEditingController();
  final TextEditingController _detailDescController = TextEditingController();
  final TextEditingController _priceController = TextEditingController(text: '0');
  final TextEditingController _thumbnailController = TextEditingController();

  List<String> _topics = const [
    'Frontend',
    'Backend',
    'Mobile',
    'Database',
    'Programming',
    'UI/UX',
  ];
  String _topic = 'Frontend';
  String _status = 'Draft';
  bool _isSaving = false;

  String? _titleError;
  String? _shortDescError;
  String? _priceError;
  String? _thumbnailError;

  bool get _isEditing => widget.course != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.course;
    if (existing != null) {
      _titleController.text = existing.title;
      _shortDescController.text = existing.description;
      _detailDescController.text = existing.detailedDescription;
      _priceController.text = existing.price.round().toString();
      _thumbnailController.text = existing.thumbnailUrl ?? '';
      final existingTopic = (existing.topic ?? '').trim();
      if (existingTopic.isNotEmpty) {
        _topic = existingTopic;
      }
      _status = existing.status;
    }
    _loadTopics();
  }

  Future<void> _loadTopics() async {
    try {
      final fetched = await CourseService.instance.getTopics();
      if (!mounted || fetched.isEmpty) return;
      setState(() {
        _topics = fetched;
        if (!_topics.contains(_topic)) {
          _topics = [..._topics, _topic];
        }
      });
    } catch (_) {
      // Giữ danh sách 6 chủ đề chuẩn nếu tạm không gọi được API
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _shortDescController.dispose();
    _detailDescController.dispose();
    _priceController.dispose();
    _thumbnailController.dispose();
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

  Future<void> _handleSave() async {
    if (_isSaving) return;

    final title = _titleController.text.trim();
    final shortDesc = _shortDescController.text.trim();
    final detailDesc = _detailDescController.text.trim();
    final priceText = _priceController.text.trim();
    final thumbnail = _thumbnailController.text.trim();

    String? titleErr;
    String? shortDescErr;
    String? priceErr;
    String? thumbErr;

    if (title.isEmpty) {
      titleErr = AppSettings.tr(
        'Vui lòng nhập tên khóa học.',
        'Please enter course title.',
      );
    }
    if (shortDesc.isEmpty) {
      shortDescErr = AppSettings.tr(
        'Vui lòng nhập mô tả ngắn.',
        'Please enter a short description.',
      );
    }

    final parsedPrice = double.tryParse(priceText);
    if (priceText.isEmpty || parsedPrice == null || parsedPrice < 0) {
      priceErr = AppSettings.tr(
        'Giá phải là số lớn hơn hoặc bằng 0.',
        'Price must be 0 or greater.',
      );
    }

    if (thumbnail.isNotEmpty &&
        !thumbnail.startsWith('http://') &&
        !thumbnail.startsWith('https://')) {
      thumbErr = AppSettings.tr(
        'URL phải bắt đầu bằng http:// hoặc https://.',
        'URL must start with http:// or https://.',
      );
    }

    setState(() {
      _titleError = titleErr;
      _shortDescError = shortDescErr;
      _priceError = priceErr;
      _thumbnailError = thumbErr;
    });

    if (titleErr != null ||
        shortDescErr != null ||
        priceErr != null ||
        thumbErr != null) {
      return;
    }

    final descriptionToSave = shortDesc.isNotEmpty ? shortDesc : detailDesc;
    final cleanThumb = thumbnail.isEmpty ? null : thumbnail;

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await CourseService.instance.updateAdminCourse(
          courseId: widget.course!.id,
          title: title,
          description: descriptionToSave,
          thumbnailUrl: cleanThumb,
          updateThumbnail: true,
          topic: _topic,
          updateTopic: true,
          price: parsedPrice!,
          status: _status,
        );
        if (!mounted) return;
        showAppSnackBar(
          context,
          AppSettings.tr('Đã cập nhật khóa học', 'Course updated'),
          backgroundColor: AppColors.of(context).success,
        );
      } else {
        await CourseService.instance.createAdminCourse(
          title: title,
          description: descriptionToSave,
          thumbnailUrl: cleanThumb,
          topic: _topic,
          price: parsedPrice!,
          status: _status,
        );
        if (!mounted) return;
        showAppSnackBar(
          context,
          AppSettings.tr('Đã thêm khóa học mới', 'Course added'),
          backgroundColor: AppColors.of(context).success,
        );
      }

      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        _redirectToLogin();
        return;
      }
      setState(() => _isSaving = false);
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Không thể lưu khóa học. Vui lòng thử lại.',
          'Failed to save course. Please try again.',
        ),
        backgroundColor: AppColors.of(context).danger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final previewId = widget.course?.id ?? (SampleData.courses.length + 1);
    final previewTheme = AppColors.getCoverTheme(previewId);
    final url = _thumbnailController.text.trim();
    final hasValidUrl = url.startsWith('http://') || url.startsWith('https://');

    return Scaffold(
      drawer: const AdminSidebar(activeRoute: 'courses'),

      // HEADER
      appBar: AppBar(
        toolbarHeight: 54,
        leading: IconButton(
          onPressed: () => Navigator.pop(context, false),
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(
          _isEditing
              ? AppSettings.tr('Chỉnh sửa khóa học', 'Edit course')
              : AppSettings.tr('Thêm khóa học', 'Add course'),
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimaryOf(isDark),
          ),
        ),
        actions: [
          if (_isEditing)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AdminLessonManagementScreen(
                        initialCourseId: widget.course!.id,
                      ),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.primarySoftOf(isDark),
                  foregroundColor: AppColors.primaryOf(isDark),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  AppSettings.tr('Bài học', 'Lessons'),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),

      // BODY (Responsive maxWidth 820px trên Chrome)
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
            // NHÓM 1: ẢNH BÌA & XEM TRƯỚC THUMBNAIL (16:9 vuông góc, không BorderRadius)
            _buildSectionCard(
              isDark: isDark,
              title:
                  '1. ${AppSettings.tr('ẢNH BÌA KHÓA HỌC (THUMBNAIL)', 'COURSE THUMBNAIL')}',
              children: [
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    width: double.infinity,
                    color: previewTheme.backgroundColor,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasValidUrl)
                          Image.network(
                            url,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return _buildPreviewPlaceholder(
                                previewTheme,
                                AppSettings.tr(
                                  'Không tải được ảnh từ URL',
                                  'Failed to load image',
                                ),
                              );
                            },
                          )
                        else
                          _buildPreviewPlaceholder(
                            previewTheme,
                            AppSettings.tr(
                              'Xem trước ảnh bìa (mặc định màu đơn sắc)',
                              'Thumbnail preview (solid fallback)',
                            ),
                          ),
                        Positioned(
                          top: 10,
                          left: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black38,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _topic,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                _buildFieldLabel(
                  AppSettings.tr(
                    'URL hình ảnh thumbnail',
                    'Thumbnail image URL',
                  ),
                  isDark,
                ),
                TextField(
                  controller: _thumbnailController,
                  keyboardType: TextInputType.url,
                  onChanged: (_) {
                    setState(() => _thumbnailError = null);
                  },
                  decoration: InputDecoration(
                    hintText: 'https://example.com/course-cover.jpg',
                    errorText: _thumbnailError,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // NHÓM 2: THÔNG TIN CƠ BẢN
            _buildSectionCard(
              isDark: isDark,
              title: '2. ${AppSettings.tr('THÔNG TIN CƠ BẢN', 'BASIC INFORMATION')}',
              children: [
                _buildFieldLabel(
                  '${AppSettings.tr('Tên khóa học', 'Course title')} *',
                  isDark,
                ),
                TextField(
                  controller: _titleController,
                  onChanged: (_) {
                    if (_titleError != null) {
                      setState(() => _titleError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: AppSettings.tr(
                      'VD: Lập trình Flutter thực chiến',
                      'e.g. Practical Flutter Development',
                    ),
                    errorText: _titleError,
                  ),
                ),
                const SizedBox(height: 12),
                _buildFieldLabel(
                  '${AppSettings.tr('Mô tả ngắn', 'Short description')} *',
                  isDark,
                ),
                TextField(
                  controller: _shortDescController,
                  minLines: 2,
                  maxLines: 3,
                  onChanged: (_) {
                    if (_shortDescError != null) {
                      setState(() => _shortDescError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: AppSettings.tr(
                      'Tóm tắt 1-2 câu hiển thị trên thẻ khóa học...',
                      '1-2 sentences shown on course card...',
                    ),
                    errorText: _shortDescError,
                  ),
                ),
                const SizedBox(height: 12),
                _buildFieldLabel(
                  AppSettings.tr('Mô tả chi tiết', 'Detailed description'),
                  isDark,
                ),
                TextField(
                  controller: _detailDescController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: AppSettings.tr(
                      'Mục tiêu khóa học, kiến thức đạt được và đối tượng phù hợp...',
                      'Course objectives, outcomes, and target audience...',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // NHÓM 3: PHÂN LOẠI, GIÁ & TRẠNG THÁI
            _buildSectionCard(
              isDark: isDark,
              title:
                  '3. ${AppSettings.tr('PHÂN LOẠI, GIÁ & TRẠNG THÁI', 'CATEGORY, PRICING & STATUS')}',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel(
                            AppSettings.tr('Chủ đề', 'Topic'),
                            isDark,
                          ),
                          _buildDropdown(
                            value: _topics.contains(_topic)
                                ? _topic
                                : _topics.first,
                            isDark: isDark,
                            items: [
                              for (final tp in _topics)
                                DropdownMenuItem(
                                  value: tp,
                                  child: Text(
                                    tp,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _topic = val);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel(
                            AppSettings.tr('Trạng thái', 'Status'),
                            isDark,
                          ),
                          _buildDropdown(
                            value: _status,
                            isDark: isDark,
                            items: [
                              for (final st in SampleData.courseStatuses)
                                DropdownMenuItem(
                                  value: st,
                                  child: Text(SampleData.getStatusLabel(st)),
                                ),
                            ],
                            onChanged: (val) {
                              if (val != null) setState(() => _status = val);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _buildFieldLabel(
                  AppSettings.tr('Giá khóa học (VNĐ)', 'Course price (VND)'),
                  isDark,
                ),
                TextField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) {
                    if (_priceError != null) {
                      setState(() => _priceError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: AppSettings.tr(
                      'Nhập 0 nếu miễn phí',
                      'Enter 0 for free',
                    ),
                    errorText: _priceError,
                  ),
                ),
              ],
            ),
                ],
              ),
            ),
          ),
        ),
      ),

      // FOOTER: Thanh nút Hủy & Lưu cố định
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(isDark),
          border: Border(
            top: BorderSide(color: AppColors.borderOf(isDark), width: 1),
          ),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondaryOf(isDark),
                      side: BorderSide(color: AppColors.borderOf(isDark)),
                    ),
                    child: Text(
                      AppSettings.tr('Hủy', 'Cancel'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _handleSave,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditing
                                ? AppSettings.tr('Lưu thay đổi', 'Save changes')
                                : AppSettings.tr('Lưu khóa học', 'Save course'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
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

  Widget _buildPreviewPlaceholder(CourseCoverTheme theme, String text) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: theme.accentColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(theme.icon, size: 28, color: Colors.white),
        ),
        const SizedBox(height: 8),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11.5,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSectionCard({
    required bool isDark,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.borderOf(isDark),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AppColors.primaryOf(isDark),
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimaryOf(isDark),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required bool isDark,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(isDark),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderOf(isDark), width: 1),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceOf(isDark),
          style: TextStyle(
            fontSize: 13,
            color: AppColors.textPrimaryOf(isDark),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

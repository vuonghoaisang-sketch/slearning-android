// ===============================================================
// MODEL BÀI HỌC (tương thích JSON từ Flask REST API)
// Bổ sung shortDesc, duration, status để khớp giao diện Quản lý bài học
// ===============================================================
class LessonModel {
  // Mã bài học
  final int id;

  // Mã khóa học chứa bài học này
  final int courseId;

  // Tiêu đề bài học
  final String title;

  // Mô tả ngắn gọn hiển thị ở trang quản lý bài học
  final String shortDesc;

  // Nội dung chi tiết bài học
  final String content;

  // Đường dẫn video (có thể null nếu là bài đọc)
  final String? videoUrl;

  // Thời lượng bài học (VD: '12 phút')
  final String duration;

  // Trạng thái bài học: 'Published' | 'Draft'
  final String status;

  // Thứ tự bài học trong khóa (1, 2, 3...)
  final int lessonOrder;

  // Học viên đã hoàn thành bài học hay chưa
  final bool isCompleted;

  // Thời điểm hoàn thành bài học (ISO-8601 từ Flask Backend, có thể null)
  final String? completedAt;

  LessonModel({
    required this.id,
    required this.courseId,
    required this.title,
    this.shortDesc = '',
    required this.content,
    this.videoUrl,
    this.duration = '15 phút',
    this.status = 'Published',
    required this.lessonOrder,
    this.isCompleted = false,
    this.completedAt,
  });

  // Chuyển JSON từ Flask API thành đối tượng LessonModel
  factory LessonModel.fromJson(Map<String, dynamic> json) {
    final rawVideo = json['video_url']?.toString().trim();
    // Ưu tiên trường 'position' của Flask Backend, fallback sang 'lesson_order' cho dữ liệu mẫu
    final rawOrder = json['position'] ?? json['lesson_order'] ?? 1;
    final rawStatus = (json['status'] ?? 'Published').toString().trim();
    final normalizedStatus =
        rawStatus.toUpperCase() == 'DRAFT' ? 'Draft' : 'Published';

    final rawCompletedAt = json['completed_at']?.toString().trim();

    return LessonModel(
      id: int.tryParse((json['id'] ?? 0).toString()) ?? 0,
      courseId: int.tryParse((json['course_id'] ?? 0).toString()) ?? 0,
      title: (json['title'] ?? '').toString(),
      shortDesc: (json['short_desc'] ?? '').toString(),
      content: (json['content'] ?? '').toString(),
      videoUrl: (rawVideo != null && rawVideo.isNotEmpty) ? rawVideo : null,
      duration: (json['duration'] ?? '15 phút').toString(),
      status: normalizedStatus,
      lessonOrder: int.tryParse(rawOrder.toString()) ?? 1,
      isCompleted: json['is_completed'] == true || json['is_completed'] == 1,
      completedAt:
          (rawCompletedAt != null && rawCompletedAt.isNotEmpty)
              ? rawCompletedAt
              : null,
    );
  }

  // Chuyển đối tượng thành JSON tương thích định hướng Flask API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'course_id': courseId,
      'title': title,
      'short_desc': shortDesc,
      'content': content,
      'video_url': videoUrl,
      'duration': duration,
      'status': status,
      'lesson_order': lessonOrder,
      'is_completed': isCompleted,
      'completed_at': completedAt,
    };
  }

  // Tạo bản sao mới khi sửa bài học, đổi thứ tự hoặc đổi trạng thái hoàn thành
  LessonModel copyWith({
    String? title,
    String? shortDesc,
    String? content,
    String? videoUrl,
    String? duration,
    String? status,
    int? lessonOrder,
    bool? isCompleted,
    String? completedAt,
  }) {
    return LessonModel(
      id: id,
      courseId: courseId,
      title: title ?? this.title,
      shortDesc: shortDesc ?? this.shortDesc,
      content: content ?? this.content,
      videoUrl: videoUrl,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      lessonOrder: lessonOrder ?? this.lessonOrder,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

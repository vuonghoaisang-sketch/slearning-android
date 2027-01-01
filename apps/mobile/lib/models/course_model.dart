// ===============================================================
// MODEL KHÓA HỌC (tương thích JSON từ Flask REST API)
// Bổ sung các trường hiển thị khớp bản HTML (danh mục, trình độ, trạng thái, tag...)
// ===============================================================
class CourseModel {
  // Mã khóa học
  final int id;

  // Tên khóa học
  final String title;

  // Mô tả ngắn hiển thị trên thẻ khóa học
  final String description;

  // Mô tả chi tiết hiển thị ở màn chi tiết / form quản trị
  final String detailedDescription;

  // Danh mục khóa học (VD: Mobile Development, Database...)
  final String category;

  // Chủ đề khóa học thực tế từ PostgreSQL (Frontend, Backend, Mobile, Database, Programming, UI/UX)
  final String? topic;

  // Trình độ: 'Beginner' | 'Intermediate' | 'Advanced'
  final String level;

  // Trạng thái: 'Published' | 'Draft' | 'Archived'
  final String status;

  // Số lượt học viên đăng ký (dùng cho thống kê Admin)
  final int enrollCount;

  // Ngày tạo khóa học (chuỗi hiển thị dd/MM/yyyy)
  final String createdAt;

  // Giá tiền (VNĐ). Bằng 0 nghĩa là Miễn phí
  final double price;

  // Đường dẫn ảnh bìa (có thể null -> dùng màu nền đơn + icon)
  final String? thumbnailUrl;

  // Danh sách mã tag dùng để lọc nhanh ('mobile', 'backend', 'database', 'uiux', 'tools')
  final List<String> tags;

  // Các trường tiến độ thực tế trả về từ GET /api/my-courses
  final int? totalLessons;
  final int completedLessons;
  final int progressPercent;
  final String? enrolledAt;

  CourseModel({
    required this.id,
    required this.title,
    required this.description,
    String? detailedDescription,
    this.category = 'Mobile Development',
    this.topic,
    this.level = 'Beginner',
    this.status = 'Published',
    this.enrollCount = 0,
    this.createdAt = '',
    required this.price,
    this.thumbnailUrl,
    this.tags = const [],
    this.totalLessons,
    this.completedLessons = 0,
    this.progressPercent = 0,
    this.enrolledAt,
  }) : detailedDescription = detailedDescription ?? description;

  // Chuyển JSON từ Flask API thành đối tượng CourseModel
  factory CourseModel.fromJson(Map<String, dynamic> json) {
    // Ưu tiên trường 'image_url' / 'thumbnail' của Flask Backend, fallback 'thumbnail_url'
    final rawThumbnail =
        (json['image_url'] ?? json['thumbnail'] ?? json['thumbnail_url'])
            ?.toString()
            .trim();
    final desc = (json['description'] ?? '').toString();
    final rawTags = json['tags'];
    final parsedTags = rawTags is List
        ? rawTags.map((e) => e.toString()).toList()
        : <String>[];

    // Chuẩn hóa status từ cả dạng viết HOA (Flask) và viết thường chữ đầu (SampleData)
    final rawStatus = (json['status'] ?? 'Published').toString().trim();
    final upperStatus = rawStatus.toUpperCase();
    final normalizedStatus = upperStatus == 'DRAFT'
        ? 'Draft'
        : (upperStatus == 'ARCHIVED' ? 'Archived' : 'Published');

    final enrollment = json['enrollment'];
    final enrolledAt =
        enrollment is Map ? enrollment['enrolled_at']?.toString() : null;

    final rawTotalLessons = json['lesson_count'] ?? json['total_lessons'];
    final parsedTotalLessons = rawTotalLessons == null
        ? null
        : int.tryParse(rawTotalLessons.toString());

    final rawTopic = json['topic']?.toString().trim();

    return CourseModel(
      id: int.tryParse((json['id'] ?? 0).toString()) ?? 0,
      title: (json['title'] ?? '').toString(),
      description: desc,
      detailedDescription:
          (json['detailed_description'] ?? desc).toString(),
      category: (json['category'] ?? 'Mobile Development').toString(),
      topic: (rawTopic != null && rawTopic.isNotEmpty) ? rawTopic : null,
      level: (json['level'] ?? 'Beginner').toString(),
      status: normalizedStatus,
      enrollCount: int.tryParse((json['enroll_count'] ?? 0).toString()) ?? 0,
      createdAt: (json['created_at'] ?? '').toString(),
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0,
      thumbnailUrl: (rawThumbnail != null && rawThumbnail.isNotEmpty)
          ? rawThumbnail
          : null,
      tags: parsedTags,
      totalLessons: parsedTotalLessons,
      completedLessons:
          int.tryParse((json['completed_lessons'] ?? 0).toString()) ?? 0,
      progressPercent:
          int.tryParse((json['progress_percent'] ?? 0).toString()) ?? 0,
      enrolledAt: enrolledAt,
    );
  }

  // Chuyển đối tượng thành JSON để gửi lên API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'detailed_description': detailedDescription,
      'category': category,
      'topic': topic,
      'level': level,
      'status': status,
      'enroll_count': enrollCount,
      'created_at': createdAt,
      'price': price,
      'thumbnail_url': thumbnailUrl,
      'tags': tags,
    };
  }

  // Tạo bản sao mới khi chỉnh sửa khóa học
  CourseModel copyWith({
    int? id,
    String? title,
    String? description,
    String? detailedDescription,
    String? category,
    String? topic,
    String? level,
    String? status,
    int? enrollCount,
    String? createdAt,
    double? price,
    String? thumbnailUrl,
    List<String>? tags,
    int? totalLessons,
    int? completedLessons,
    int? progressPercent,
    String? enrolledAt,
  }) {
    return CourseModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      detailedDescription: detailedDescription ?? this.detailedDescription,
      category: category ?? this.category,
      topic: topic ?? this.topic,
      level: level ?? this.level,
      status: status ?? this.status,
      enrollCount: enrollCount ?? this.enrollCount,
      createdAt: createdAt ?? this.createdAt,
      price: price ?? this.price,
      thumbnailUrl: thumbnailUrl,
      tags: tags ?? this.tags,
      totalLessons: totalLessons ?? this.totalLessons,
      completedLessons: completedLessons ?? this.completedLessons,
      progressPercent: progressPercent ?? this.progressPercent,
      enrolledAt: enrolledAt ?? this.enrolledAt,
    );
  }

  // Định dạng giá tiền theo VNĐ (ví dụ: 299000 -> "299.000 đ", 0 -> "Miễn phí")
  String get formattedPrice {
    if (price <= 0) {
      return 'Miễn phí';
    }
    final intPrice = price.round().toString();
    final buffer = StringBuffer();
    int count = 0;

    for (int i = intPrice.length - 1; i >= 0; i--) {
      buffer.write(intPrice[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }

    return '${buffer.toString().split('').reversed.join()} đ';
  }
}

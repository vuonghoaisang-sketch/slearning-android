import '../constants/app_styles.dart';
import '../models/course_model.dart';
import '../models/lesson_model.dart';
import '../models/user_model.dart';

// ===============================================================
// DANH MỤC, TRÌNH ĐỘ, TRẠNG THÁI & TAG DÙNG CHUNG (KHỚP FILE HTML)
// ===============================================================
class CourseTagItem {
  final String id;
  final String labelVi;
  final String labelEn;

  const CourseTagItem({
    required this.id,
    required this.labelVi,
    required this.labelEn,
  });

  String get label => AppSettings.tr(labelVi, labelEn);
}

class AdminCategoryItem {
  final String id;
  final String label;
  final String hint;

  const AdminCategoryItem({
    required this.id,
    required this.label,
    required this.hint,
  });
}

// ===============================================================
// DỮ LIỆU MẪU TRONG RAM (KHỚP 100% BẢN HTML PREVIEW)
// Sử dụng tạm trước khi kết nối Flask REST API ở giai đoạn sau
// ===============================================================
class SampleData {
  // Người dùng đang đăng nhập trong phiên hiện tại (null nếu là khách)
  static UserModel? currentUser;

  // Tổng số học viên giả lập hiển thị trên Admin Dashboard
  static int totalStudentsCount = 148;

  // Danh sách tag dùng chung cho lọc khóa học, thẻ khóa học và form Admin
  static const List<CourseTagItem> courseTags = [
    CourseTagItem(id: 'mobile', labelVi: 'Mobile', labelEn: 'Mobile'),
    CourseTagItem(id: 'backend', labelVi: 'Backend', labelEn: 'Backend'),
    CourseTagItem(id: 'database', labelVi: 'Database', labelEn: 'Database'),
    CourseTagItem(id: 'uiux', labelVi: 'UI/UX', labelEn: 'UI/UX'),
    CourseTagItem(id: 'tools', labelVi: 'Công cụ', labelEn: 'Tools'),
  ];

  // Danh mục khóa học dành cho Admin
  static const List<AdminCategoryItem> adminCategories = [
    AdminCategoryItem(
      id: 'Programming',
      label: 'Programming',
      hint: 'Python, Java, C++',
    ),
    AdminCategoryItem(
      id: 'Web Development',
      label: 'Web Development',
      hint: 'HTML, CSS, JS',
    ),
    AdminCategoryItem(
      id: 'Mobile Development',
      label: 'Mobile Development',
      hint: 'Flutter, Android',
    ),
    AdminCategoryItem(
      id: 'UI/UX Design',
      label: 'UI/UX Design',
      hint: 'Figma',
    ),
    AdminCategoryItem(
      id: 'Database',
      label: 'Database',
      hint: 'SQL, PostgreSQL',
    ),
    AdminCategoryItem(
      id: 'Tools & Version Control',
      label: 'Tools & Version Control',
      hint: 'Git, GitHub',
    ),
  ];

  static const List<String> courseLevels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  static const List<String> courseStatuses = ['Published', 'Draft'];

  // Lấy tên hiển thị của Tag
  static String getTagLabel(String tagId) {
    for (final tag in courseTags) {
      if (tag.id == tagId) {
        return tag.label;
      }
    }
    return tagId;
  }

  // Lấy tên hiển thị trình độ
  static String getLevelLabel(String level) {
    if (level == 'Intermediate') return AppSettings.tr('Trung cấp', 'Intermediate');
    if (level == 'Advanced') return AppSettings.tr('Nâng cao', 'Advanced');
    return AppSettings.tr('Cơ bản', 'Beginner');
  }

  // Lấy tên hiển thị trạng thái
  static String getStatusLabel(String status) {
    if (status == 'Published') return AppSettings.tr('Đã xuất bản', 'Published');
    if (status == 'Archived') return AppSettings.tr('Lưu trữ', 'Archived');
    return AppSettings.tr('Bản nháp', 'Draft');
  }

  // Danh sách 2 tài khoản mẫu để kiểm thử Học viên & Admin
  static final List<UserModel> users = [
    UserModel.fromJson({
      'id': 1,
      'full_name': 'Nguyễn Minh Anh',
      'email': 'hocvien@slearning.vn',
      'role': 'USER',
    }),
    UserModel.fromJson({
      'id': 2,
      'full_name': 'Trần Quốc Bảo',
      'email': 'admin@slearning.vn',
      'role': 'ADMIN',
    }),
  ];

  // Danh sách 5 khóa học mẫu khớp file HTML preview
  static final List<CourseModel> courses = [
    CourseModel.fromJson({
      'id': 1,
      'title': 'Lập trình Flutter cơ bản',
      'description':
          'Làm quen các widget nền tảng Scaffold, Column, Row, ListView và xử lý form trên Android.',
      'detailed_description':
          'Khóa học trang bị nền tảng vững chắc để xây dựng ứng dụng Android bằng Flutter & Dart. Bạn sẽ thực hành tổ chức cấu trúc thư mục, thiết kế bố cục phản hồi, điều hướng màn hình và kiểm tra dữ liệu đầu vào.',
      'category': 'Mobile Development',
      'level': 'Beginner',
      'status': 'Published',
      'enroll_count': 64,
      'created_at': '12/03/2026',
      'price': 299000,
      'thumbnail_url': null,
      'tags': ['mobile'],
    }),
    CourseModel.fromJson({
      'id': 2,
      'title': 'Xây dựng REST API với Flask',
      'description':
          'Hướng dẫn tạo API bằng Python Flask, tổ chức route rõ ràng, trả JSON và xác thực cơ bản.',
      'detailed_description':
          'Xây dựng hệ thống backend Flask REST API chuẩn chỉnh phục vụ đồng thời cho Website và ứng dụng Android. Bao gồm tổ chức Blueprint, chuẩn hóa phản hồi JSON và phân quyền người dùng.',
      'category': 'Programming',
      'level': 'Intermediate',
      'status': 'Published',
      'enroll_count': 51,
      'created_at': '18/03/2026',
      'price': 349000,
      'thumbnail_url': null,
      'tags': ['backend'],
    }),
    CourseModel.fromJson({
      'id': 3,
      'title': 'Cơ sở dữ liệu PostgreSQL thực hành',
      'description':
          'Thiết kế bảng quan hệ, viết truy vấn SQL tối ưu và kết nối PostgreSQL với backend Python.',
      'detailed_description':
          'Thực hành thiết kế lược đồ cơ sở dữ liệu thực tế cho nền tảng học trực tuyến, viết câu lệnh truy vấn tối ưu, sử dụng ràng buộc khóa ngoại và kết nối nhiều bảng hiệu quả.',
      'category': 'Database',
      'level': 'Intermediate',
      'status': 'Published',
      'enroll_count': 39,
      'created_at': '24/03/2026',
      'price': 249000,
      'thumbnail_url': null,
      'tags': ['database', 'backend'],
    }),
    CourseModel.fromJson({
      'id': 4,
      'title': 'Thiết kế UI/UX di động cơ bản',
      'description':
          'Nắm vững bố cục màn hình, phân cấp chữ, màu sắc đơn sắc và trải nghiệm người dùng Android.',
      'detailed_description':
          'Hướng dẫn quy trình thiết kế giao diện ứng dụng di động bằng Figma: xây dựng hệ thống màu sắc, tỷ lệ khoảng cách, phân cấp chữ và thử nghiệm luồng người dùng thực tế.',
      'category': 'UI/UX Design',
      'level': 'Beginner',
      'status': 'Draft',
      'enroll_count': 22,
      'created_at': '02/04/2026',
      'price': 199000,
      'thumbnail_url': null,
      'tags': ['uiux', 'mobile'],
    }),
    CourseModel.fromJson({
      'id': 5,
      'title': 'Git & GitHub cho đồ án nhóm',
      'description':
          'Quản lý branch, tạo Pull Request, review code và xử lý xung đột khi làm đồ án nhóm.',
      'detailed_description':
          'Trang bị kỹ năng quản lý phiên bản thực tế giúp nhóm sinh viên phối hợp trơn tru trên GitHub mà không làm mất code hay gây lỗi nhánh chính.',
      'category': 'Tools & Version Control',
      'level': 'Beginner',
      'status': 'Published',
      'enroll_count': 78,
      'created_at': '08/04/2026',
      'price': 0,
      'thumbnail_url': null,
      'tags': ['tools'],
    }),
  ];

  // Danh sách bài học mẫu (15 bài thuộc 5 khóa học)
  static final List<LessonModel> lessons = [
    // Khóa 1: Flutter cơ bản
    LessonModel.fromJson({
      'id': 101,
      'course_id': 1,
      'title': 'Giới thiệu Flutter và cấu trúc dự án',
      'short_desc': 'Tổng quan kiến trúc Flutter, thư mục lib và điểm khởi chạy main.dart.',
      'video_url': 'https://slearning.vn/videos/flutter-01',
      'duration': '12 phút',
      'status': 'Published',
      'lesson_order': 1,
      'content':
          'Tìm hiểu Flutter là gì, cách tổ chức thư mục lib gồm models, screens, widgets, services và vai trò của file main.dart khi khởi chạy ứng dụng Android.',
      'is_completed': true,
    }),
    LessonModel.fromJson({
      'id': 102,
      'course_id': 1,
      'title': 'Scaffold, AppBar và bố cục Column / Row',
      'short_desc': 'Dựng khung giao diện chuẩn và căn chỉnh khoảng cách hợp lý.',
      'video_url': 'https://slearning.vn/videos/flutter-02',
      'duration': '18 phút',
      'status': 'Published',
      'lesson_order': 2,
      'content':
          'Scaffold tạo khung chuẩn cho một màn hình gồm AppBar, body và BottomNavigationBar. Kết hợp Column, Row, Padding và SizedBox giúp bố cục rõ ràng.',
      'is_completed': true,
    }),
    LessonModel.fromJson({
      'id': 103,
      'course_id': 1,
      'title': 'Danh sách GridView và thẻ CourseCard',
      'short_desc': 'Tái sử dụng widget hiển thị danh sách khóa học 2 cột gọn gàng.',
      'video_url': 'https://slearning.vn/videos/flutter-03',
      'duration': '20 phút',
      'status': 'Published',
      'lesson_order': 3,
      'content':
          'Sử dụng GridView 2 cột hiển thị khóa học vuông vức, gọn mắt và tách CourseCard thành widget dùng chung.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 104,
      'course_id': 1,
      'title': 'Điều hướng Navigator và xử lý Form',
      'short_desc': 'Chuyển màn hình với Navigator và validate TextField cơ bản.',
      'video_url': 'https://slearning.vn/videos/flutter-04',
      'duration': '16 phút',
      'status': 'Draft',
      'lesson_order': 4,
      'content':
          'Tìm hiểu Navigator.push, Navigator.pop và cách kiểm tra dữ liệu đầu vào với TextField trong màn hình đăng nhập, đăng ký.',
      'is_completed': false,
    }),

    // Khóa 2: Flask REST API
    LessonModel.fromJson({
      'id': 201,
      'course_id': 2,
      'title': 'Khởi tạo dự án Flask và cấu trúc thư mục',
      'short_desc': 'Thiết lập môi trường ảo Python và chạy ứng dụng Flask đầu tiên.',
      'video_url': 'https://slearning.vn/videos/flask-01',
      'duration': '14 phút',
      'status': 'Published',
      'lesson_order': 1,
      'content':
          'Cài đặt môi trường ảo Python, tổ chức blueprint và chạy server Flask đầu tiên phục vụ cho cả Web và ứng dụng Android.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 202,
      'course_id': 2,
      'title': 'Thiết kế RESTful Route và phản hồi JSON',
      'short_desc': 'Tổ chức endpoint GET, POST, PUT, DELETE và mã trạng thái HTTP.',
      'video_url': 'https://slearning.vn/videos/flask-02',
      'duration': '22 phút',
      'status': 'Published',
      'lesson_order': 2,
      'content':
          'Xây dựng các endpoint GET, POST, PUT, DELETE chuẩn mực và trả về mã trạng thái HTTP rõ ràng.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 203,
      'course_id': 2,
      'title': 'Xác thực người dùng và kết nối PostgreSQL',
      'short_desc': 'Lưu dữ liệu người dùng và phân quyền Học viên / Quản trị viên.',
      'video_url': 'https://slearning.vn/videos/flask-03',
      'duration': '25 phút',
      'status': 'Published',
      'lesson_order': 3,
      'content':
          'Lưu trữ dữ liệu người dùng, khóa học trong PostgreSQL và kiểm tra quyền truy cập giữa Học viên và Quản trị viên.',
      'is_completed': false,
    }),

    // Khóa 3: PostgreSQL
    LessonModel.fromJson({
      'id': 301,
      'course_id': 3,
      'title': 'Tạo bảng, khóa chính và khóa ngoại',
      'short_desc': 'Thiết kế bảng users, courses, lessons và ràng buộc dữ liệu.',
      'video_url': 'https://slearning.vn/videos/pg-01',
      'duration': '17 phút',
      'status': 'Published',
      'lesson_order': 1,
      'content':
          'Mô hình hóa bảng users, courses, lessons và thiết lập ràng buộc khóa ngoại đảm bảo toàn vẹn dữ liệu.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 302,
      'course_id': 3,
      'title': 'Truy vấn dữ liệu với SELECT và WHERE',
      'short_desc': 'Lọc, tìm kiếm và sắp xếp dữ liệu khóa học bằng SQL.',
      'video_url': 'https://slearning.vn/videos/pg-02',
      'duration': '15 phút',
      'status': 'Published',
      'lesson_order': 2,
      'content':
          'Lọc, sắp xếp và tìm kiếm khóa học theo từ khóa hoặc mức giá trực tiếp bằng câu lệnh SQL.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 303,
      'course_id': 3,
      'title': 'Kết nối nhiều bảng bằng JOIN',
      'short_desc': 'Kết hợp thông tin khóa học và tiến độ học tập với INNER/LEFT JOIN.',
      'video_url': 'https://slearning.vn/videos/pg-03',
      'duration': '21 phút',
      'status': 'Published',
      'lesson_order': 3,
      'content':
          'Kết hợp dữ liệu khóa học và tiến độ bài học của từng học viên bằng INNER JOIN và LEFT JOIN.',
      'is_completed': false,
    }),

    // Khóa 4: UI/UX
    LessonModel.fromJson({
      'id': 401,
      'course_id': 4,
      'title': 'Phân cấp thông tin và màu sắc đơn sắc',
      'short_desc': 'Cách phối màu chủ đạo, khoảng trắng và viền mảnh 1px.',
      'video_url': 'https://slearning.vn/videos/uiux-01',
      'duration': '16 phút',
      'status': 'Published',
      'lesson_order': 1,
      'content':
          'Phối màu chủ đạo kết hợp nền sáng, viền mảnh 1px và cỡ chữ rõ ràng mà không cần dùng gradient.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 402,
      'course_id': 4,
      'title': 'Chế độ Sáng / Tối và chống tràn bố cục',
      'short_desc': 'Kiểm soát độ tương phản và tối ưu bố cục cho màn hình nhỏ.',
      'video_url': 'https://slearning.vn/videos/uiux-02',
      'duration': '19 phút',
      'status': 'Draft',
      'lesson_order': 2,
      'content':
          'Đảm bảo độ tương phản tốt trên cả hai chế độ Sáng/Tối và không gặp lỗi overflow trên màn hình nhỏ.',
      'is_completed': false,
    }),

    // Khóa 5: Git & GitHub
    LessonModel.fromJson({
      'id': 501,
      'course_id': 5,
      'title': 'Cài đặt Git và quy trình commit chuẩn',
      'short_desc': 'Làm quen với git status, git add và thông điệp commit rõ ràng.',
      'video_url': 'https://slearning.vn/videos/git-01',
      'duration': '11 phút',
      'status': 'Published',
      'lesson_order': 1,
      'content':
          'Làm quen với git status, git add, git commit và cách viết thông điệp commit ngắn gọn, dễ theo dõi.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 502,
      'course_id': 5,
      'title': 'Làm việc với Branch và Pull Request',
      'short_desc': 'Tạo nhánh tính năng riêng và review code trước khi merge.',
      'video_url': 'https://slearning.vn/videos/git-02',
      'duration': '15 phút',
      'status': 'Published',
      'lesson_order': 2,
      'content':
          'Tạo nhánh tính năng riêng, đẩy mã nguồn lên GitHub và kiểm tra thay đổi trước khi gộp vào nhánh chính.',
      'is_completed': false,
    }),
    LessonModel.fromJson({
      'id': 503,
      'course_id': 5,
      'title': 'Xử lý xung đột mã nguồn an toàn',
      'short_desc': 'Nhận diện và giải quyết merge conflict nhanh chóng.',
      'video_url': 'https://slearning.vn/videos/git-03',
      'duration': '13 phút',
      'status': 'Published',
      'lesson_order': 3,
      'content':
          'Cách phát hiện và giải quyết merge conflict nhanh chóng khi nhiều thành viên sửa cùng một file.',
      'is_completed': false,
    }),
  ];

  // Các khóa học đã đăng ký sẵn (khớp bản HTML: khóa 1 đã đăng ký)
  static final Set<int> enrolledCourseIds = {1};

  // Giỏ hàng mặc định PHẢI trống (đã chuyển sang gọi API thật /api/cart)
  static final List<int> cartIds = [];
  static final Set<int> selectedCartIds = {};

  // Phương thức thanh toán đang chọn ('momo' | 'qr' | 'card')
  static String paymentMethod = 'momo';

  // ---------------- CÁC HÀM HỖ TRỢ KHÓA HỌC & BÀI HỌC ----------------

  static List<LessonModel> getLessonsByCourseId(int courseId) {
    final result =
        lessons.where((lesson) => lesson.courseId == courseId).toList();
    result.sort((a, b) => a.lessonOrder.compareTo(b.lessonOrder));
    return result;
  }

  static bool isEnrolled(int courseId) {
    return enrolledCourseIds.contains(courseId);
  }

  static void enrollCourse(int courseId) {
    enrolledCourseIds.add(courseId);
    cartIds.remove(courseId);
    selectedCartIds.remove(courseId);
  }

  static int getCompletedCount(int courseId) {
    return lessons
        .where((lesson) => lesson.courseId == courseId && lesson.isCompleted)
        .length;
  }

  static int getTotalCompletedLessons() {
    return lessons
        .where(
          (lesson) =>
              enrolledCourseIds.contains(lesson.courseId) && lesson.isCompleted,
        )
        .length;
  }

  static int getTotalEnrollments() {
    return courses.fold(0, (sum, c) => sum + c.enrollCount);
  }

  static double getTotalRevenue() {
    return courses.fold(0, (sum, c) => sum + (c.price * c.enrollCount));
  }

  // Định dạng doanh thu gọn gàng (VD: 19.136.000 -> "19,1 tr đ")
  static String formatRevenue(double amount) {
    if (amount >= 1000000) {
      final millions = (amount / 1000000).toStringAsFixed(1);
      return AppSettings.language == 'en'
          ? '${millions}M đ'
          : '${millions.replaceAll('.', ',')} tr đ';
    }
    if (amount <= 0) {
      return '0 đ';
    }
    final intVal = amount.round().toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = intVal.length - 1; i >= 0; i--) {
      buffer.write(intVal[i]);
      count++;
      if (count % 3 == 0 && i != 0) {
        buffer.write('.');
      }
    }
    return '${buffer.toString().split('').reversed.join()} đ';
  }

  static LessonModel? toggleLessonCompleted(int lessonId) {
    final index = lessons.indexWhere((lesson) => lesson.id == lessonId);
    if (index == -1) {
      return null;
    }
    final updated = lessons[index].copyWith(
      isCompleted: !lessons[index].isCompleted,
    );
    lessons[index] = updated;
    return updated;
  }

  static List<CourseModel> getMyCourses() {
    return courses
        .where((course) => enrolledCourseIds.contains(course.id))
        .toList();
  }

  // ---------------- CÁC HÀM HỖ TRỢ GIỎ HÀNG ----------------

  static bool isInCart(int courseId) {
    return cartIds.contains(courseId) && !isEnrolled(courseId);
  }

  static List<CourseModel> getCartCourses() {
    return courses
        .where((course) => cartIds.contains(course.id) && !isEnrolled(course.id))
        .toList();
  }

  static List<CourseModel> getSelectedCartCourses() {
    return getCartCourses()
        .where((course) => selectedCartIds.contains(course.id))
        .toList();
  }

  static double getSelectedCartTotal() {
    return getSelectedCartCourses().fold(0, (sum, c) => sum + c.price);
  }

  static void addToCart(int courseId) {
    if (isEnrolled(courseId)) return;
    if (!cartIds.contains(courseId)) {
      cartIds.add(courseId);
    }
    selectedCartIds.add(courseId);
  }

  static void removeFromCart(int courseId) {
    cartIds.remove(courseId);
    selectedCartIds.remove(courseId);
  }

  static void clearCart() {
    cartIds.clear();
    selectedCartIds.clear();
  }

  static void toggleCartSelection(int courseId) {
    if (selectedCartIds.contains(courseId)) {
      selectedCartIds.remove(courseId);
    } else {
      selectedCartIds.add(courseId);
    }
  }

  static void toggleSelectAllCart() {
    final items = getCartCourses();
    final allSelected =
        items.isNotEmpty && getSelectedCartCourses().length == items.length;
    selectedCartIds.clear();
    if (!allSelected) {
      for (final item in items) {
        selectedCartIds.add(item.id);
      }
    }
  }

  static int confirmCheckout() {
    final selected = getSelectedCartCourses();
    final ids = selected.map((c) => c.id).toList();
    for (final id in ids) {
      enrolledCourseIds.add(id);
      cartIds.remove(id);
      selectedCartIds.remove(id);
    }
    return ids.length;
  }

  // ---------------- CÁC HÀM HỖ TRỢ NGƯỜI DÙNG ----------------

  static UserModel? findUserByEmail(String email) {
    final cleanEmail = email.trim().toLowerCase();
    for (final user in users) {
      if (user.email.toLowerCase() == cleanEmail) {
        return user;
      }
    }
    return null;
  }

  static UserModel registerMockUser({
    required String fullName,
    required String email,
  }) {
    final nextId = users.isEmpty
        ? 1
        : users.map((u) => u.id).reduce((a, b) => a > b ? a : b) + 1;
    final newUser = UserModel.fromJson({
      'id': nextId,
      'full_name': fullName.trim(),
      'email': email.trim().toLowerCase(),
      'role': 'USER',
    });
    users.add(newUser);
    return newUser;
  }

  // ---------------- CÁC HÀM HỖ TRỢ ADMIN (KHÓA HỌC & BÀI HỌC) ----------------

  static CourseModel addCourse({
    required String title,
    required String description,
    String? detailedDescription,
    String category = 'Mobile Development',
    String level = 'Beginner',
    String status = 'Draft',
    required double price,
    String? thumbnailUrl,
    List<String> tags = const ['mobile'],
  }) {
    final nextId = courses.isEmpty
        ? 1
        : courses.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1;
    final now = DateTime.now();
    final dd = now.day.toString().padLeft(2, '0');
    final mm = now.month.toString().padLeft(2, '0');
    final newCourse = CourseModel(
      id: nextId,
      title: title.trim(),
      description: description.trim(),
      detailedDescription:
          (detailedDescription != null && detailedDescription.trim().isNotEmpty)
              ? detailedDescription.trim()
              : description.trim(),
      category: category,
      level: level,
      status: status,
      enrollCount: 0,
      createdAt: '$dd/$mm/${now.year}',
      price: price,
      thumbnailUrl: (thumbnailUrl != null && thumbnailUrl.trim().isNotEmpty)
          ? thumbnailUrl.trim()
          : null,
      tags: tags.isEmpty ? ['mobile'] : tags,
    );
    courses.add(newCourse);

    // Tạo sẵn 1 bài mở đầu mẫu giống bản HTML
    lessons.add(
      LessonModel(
        id: nextId * 100 + 1,
        courseId: nextId,
        title: 'Bài mở đầu: Tổng quan khóa học',
        shortDesc: 'Giới thiệu lộ trình học và yêu cầu cài đặt môi trường.',
        content:
            'Nội dung bài học mẫu được tạo tự động cho khóa học mới trên Slearning.',
        videoUrl: 'https://slearning.vn/videos/intro-01',
        duration: '10 phút',
        status: 'Published',
        lessonOrder: 1,
        isCompleted: false,
      ),
    );
    return newCourse;
  }

  static void updateCourse(CourseModel updatedCourse) {
    final index = courses.indexWhere((c) => c.id == updatedCourse.id);
    if (index != -1) {
      courses[index] = updatedCourse;
    }
  }

  static void deleteCourse(int courseId) {
    courses.removeWhere((c) => c.id == courseId);
    lessons.removeWhere((l) => l.courseId == courseId);
    enrolledCourseIds.remove(courseId);
    cartIds.remove(courseId);
    selectedCartIds.remove(courseId);
  }

  static LessonModel addLesson({
    required int courseId,
    required String title,
    String shortDesc = '',
    required String content,
    String? videoUrl,
    String duration = '15 phút',
    String status = 'Published',
  }) {
    final existing = getLessonsByCourseId(courseId);
    final nextOrder = existing.length + 1;
    final nextId = existing.isEmpty
        ? courseId * 100 + 1
        : existing.map((l) => l.id).reduce((a, b) => a > b ? a : b) + 1;
    final newLesson = LessonModel(
      id: nextId,
      courseId: courseId,
      title: title.trim(),
      shortDesc: shortDesc.trim(),
      content: content.trim(),
      videoUrl: (videoUrl != null && videoUrl.trim().isNotEmpty)
          ? videoUrl.trim()
          : null,
      duration: duration,
      status: status,
      lessonOrder: nextOrder,
      isCompleted: false,
    );
    lessons.add(newLesson);
    return newLesson;
  }

  static void updateLesson(LessonModel updatedLesson) {
    final index = lessons.indexWhere((l) => l.id == updatedLesson.id);
    if (index != -1) {
      lessons[index] = updatedLesson;
    }
  }

  static void deleteLesson(int courseId, int lessonId) {
    lessons.removeWhere((l) => l.id == lessonId);
    // Đánh lại số thứ tự 1, 2, 3...
    final remaining = getLessonsByCourseId(courseId);
    for (int i = 0; i < remaining.length; i++) {
      final idx = lessons.indexWhere((l) => l.id == remaining[i].id);
      if (idx != -1) {
        lessons[idx] = lessons[idx].copyWith(lessonOrder: i + 1);
      }
    }
  }

  // Đổi thứ tự bài học Lên (-1) hoặc Xuống (+1)
  static void moveLesson(int courseId, int lessonId, int direction) {
    final list = getLessonsByCourseId(courseId);
    final currentIndex = list.indexWhere((l) => l.id == lessonId);
    final targetIndex = currentIndex + direction;
    if (currentIndex < 0 || targetIndex < 0 || targetIndex >= list.length) {
      return;
    }
    final temp = list[currentIndex];
    list[currentIndex] = list[targetIndex];
    list[targetIndex] = temp;

    for (int i = 0; i < list.length; i++) {
      final idx = lessons.indexWhere((l) => l.id == list[i].id);
      if (idx != -1) {
        lessons[idx] = lessons[idx].copyWith(lessonOrder: i + 1);
      }
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slearning_mobile/constants/app_colors.dart';
import 'package:slearning_mobile/constants/app_styles.dart';
import 'package:slearning_mobile/data/sample_data.dart';
import 'package:slearning_mobile/main.dart';
import 'package:slearning_mobile/models/course_model.dart';
import 'package:slearning_mobile/models/lesson_model.dart';
import 'package:slearning_mobile/models/user_model.dart';
import 'package:slearning_mobile/services/api_client.dart';
import 'package:slearning_mobile/services/auth_service.dart';
import 'package:slearning_mobile/services/cart_service.dart';
import 'package:slearning_mobile/services/course_service.dart';
import 'package:slearning_mobile/services/lesson_service.dart';
import 'package:slearning_mobile/widgets/lesson_video_player/video_url_helper.dart';
import 'package:slearning_mobile/widgets/study_s_logo.dart';

// FakeAuthService dùng riêng cho widget test (không cần bật Flask server)
class _FakeAuthService extends AuthService {
  UserModel? activeUser;
  String? registeredFullName;

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail == 'admin@slearning.vn') {
      activeUser = UserModel(
        id: 2,
        username: 'admin',
        fullName: 'Trần Quốc Bảo',
        email: cleanEmail,
        role: 'ADMIN',
      );
    } else if (cleanEmail == 'hocvien@slearning.vn') {
      activeUser = UserModel(
        id: 1,
        username: 'hocvien',
        fullName: 'Nguyễn Minh Anh',
        email: cleanEmail,
        role: 'USER',
      );
    } else {
      throw ApiException('Email hoặc mật khẩu không chính xác.', statusCode: 401);
    }
    ApiClient.setAuthToken('fake-jwt-token');
    SampleData.currentUser = activeUser;
    return activeUser!;
  }

  @override
  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    registeredFullName = fullName;
    return UserModel(
      id: 10,
      username: 'new_user',
      fullName: fullName,
      email: email.trim().toLowerCase(),
      role: 'USER',
    );
  }

  @override
  Future<UserModel> getMe() async {
    if (activeUser == null) {
      throw ApiException('Chưa đăng nhập.', statusCode: 401);
    }
    SampleData.currentUser = activeUser;
    return activeUser!;
  }

  @override
  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword != '12345678') {
      throw ApiException('Mật khẩu hiện tại không chính xác.', statusCode: 400);
    }
    return 'Đổi mật khẩu thành công.';
  }

  @override
  void logout() {
    activeUser = null;
    super.logout();
  }
}

// FakeCourseService dùng riêng cho widget test (không cần mạng)
class _FakeCourseService extends CourseService {
  final List<CourseModel> catalog = [
    CourseModel(
      id: 1,
      title: 'Flutter API Thực Chiến',
      description: 'Tích hợp Flask REST API với Flutter.',
      topic: 'Mobile',
      totalLessons: 2,
      price: 299000,
    ),
    CourseModel(
      id: 2,
      title: 'PostgreSQL Cơ Bản',
      description: 'Thiết kế bảng và truy vấn SQL.',
      topic: 'Database',
      totalLessons: 0,
      price: 0,
    ),
  ];

  final Map<int, List<LessonModel>> lessonsByCourse = {
    1: [
      LessonModel(
        id: 11,
        courseId: 1,
        title: 'Giới thiệu REST API',
        content: '',
        lessonOrder: 1,
      ),
      LessonModel(
        id: 12,
        courseId: 1,
        title: 'Gọi API với Dio',
        content: '',
        lessonOrder: 2,
      ),
    ],
    2: [],
  };

  final Set<int> enrolledIds = {};
  final Set<int> completedLessonIds = {11};
  bool shouldFailMyCourses = false;

  @override
  Future<List<String>> getTopics() async => const [
        'Frontend',
        'Backend',
        'Mobile',
        'Database',
        'Programming',
        'UI/UX',
      ];

  @override
  Future<List<CourseModel>> getCourses({
    String search = '',
    String? topic,
    int page = 1,
    int perPage = 50,
  }) async {
    final q = search.trim().toLowerCase();
    final t = (topic ?? '').trim().toLowerCase();
    return catalog.where((c) {
      final matchSearch = q.isEmpty || c.title.toLowerCase().contains(q);
      final matchTopic = t.isEmpty ||
          t == 'all' ||
          (c.topic ?? '').toLowerCase() == t;
      return matchSearch && matchTopic;
    }).toList();
  }

  @override
  Future<CourseDetailData> getCourseDetail(int courseId) async {
    final course = catalog.firstWhere(
      (c) => c.id == courseId,
      orElse: () => throw ApiException('Không tìm thấy khóa học.', statusCode: 404),
    );
    return CourseDetailData(
      course: course,
      lessons: List<LessonModel>.from(lessonsByCourse[courseId] ?? []),
    );
  }

  @override
  Future<String> enrollCourse(int courseId) async {
    if (enrolledIds.contains(courseId)) {
      throw ApiException('Bạn đã đăng ký khóa học này rồi.', statusCode: 409);
    }
    enrolledIds.add(courseId);
    return 'Đăng ký khóa học thành công.';
  }

  @override
  Future<List<CourseModel>> getMyCourses() async {
    if (shouldFailMyCourses) {
      throw ApiException('Không thể kết nối máy chủ.', statusCode: 500);
    }
    return catalog.where((c) => enrolledIds.contains(c.id)).map((c) {
      final courseLessons = lessonsByCourse[c.id] ?? [];
      final total = courseLessons.length;
      final completed =
          courseLessons.where((l) => completedLessonIds.contains(l.id)).length;
      final percent = total > 0 ? ((completed * 100) / total).round() : 0;
      return c.copyWith(
        totalLessons: total,
        completedLessons: completed,
        progressPercent: percent,
      );
    }).toList();
  }

  @override
  Future<List<CourseModel>> getAdminCourses({
    int page = 1,
    int perPage = 50,
  }) async {
    return List<CourseModel>.from(catalog);
  }

  @override
  Future<CourseModel> createAdminCourse({
    required String title,
    required String description,
    String? thumbnailUrl,
    String? topic,
    required double price,
    String status = 'Draft',
  }) async {
    final nextId = catalog.isEmpty
        ? 1
        : (catalog.map((c) => c.id).reduce((a, b) => a > b ? a : b) + 1);
    final created = CourseModel(
      id: nextId,
      title: title,
      description: description,
      thumbnailUrl: thumbnailUrl,
      topic: topic,
      price: price,
      status: status,
      totalLessons: 0,
    );
    catalog.insert(0, created);
    return created;
  }

  @override
  Future<CourseModel> updateAdminCourse({
    required int courseId,
    String? title,
    String? description,
    String? thumbnailUrl,
    bool updateThumbnail = false,
    String? topic,
    bool updateTopic = false,
    double? price,
    String? status,
  }) async {
    final index = catalog.indexWhere((c) => c.id == courseId);
    if (index == -1) {
      throw ApiException('Không tìm thấy khóa học.', statusCode: 404);
    }
    final old = catalog[index];
    final updated = old.copyWith(
      title: title ?? old.title,
      description: description ?? old.description,
      thumbnailUrl: updateThumbnail ? thumbnailUrl : old.thumbnailUrl,
      topic: updateTopic ? topic : old.topic,
      price: price ?? old.price,
      status: status ?? old.status,
    );
    catalog[index] = updated;
    return updated;
  }

  @override
  Future<CourseModel> archiveAdminCourse(int courseId) async {
    return updateAdminCourse(courseId: courseId, status: 'Archived');
  }
}

// FakeLessonService dùng riêng cho widget test Task 04
class _FakeLessonService extends LessonService {
  final _FakeCourseService courseService;
  int completeCallCount = 0;

  _FakeLessonService(this.courseService);

  @override
  Future<LessonModel> getLessonDetail(int lessonId) async {
    if (lessonId == 11) {
      return LessonModel(
        id: 11,
        courseId: 1,
        title: 'Giới thiệu REST API',
        content: 'Nội dung thật từ Backend REST API.',
        videoUrl: 'https://example.com/videos/rest-01',
        lessonOrder: 1,
        isCompleted: courseService.completedLessonIds.contains(11),
      );
    }
    return LessonModel(
      id: 12,
      courseId: 1,
      title: 'Gọi API với Dio',
      content: 'Hướng dẫn dùng Dio gửi JWT trong Header.',
      videoUrl: null,
      lessonOrder: 2,
      isCompleted: courseService.completedLessonIds.contains(12),
    );
  }

  @override
  Future<String> completeLesson(int lessonId) async {
    completeCallCount++;
    courseService.completedLessonIds.add(lessonId);
    return 'Bài học đã được đánh dấu hoàn thành.';
  }

  @override
  Future<List<LessonModel>> getAdminLessons(int courseId) async {
    final list = List<LessonModel>.from(
      courseService.lessonsByCourse[courseId] ?? [],
    );
    list.sort((a, b) => a.lessonOrder.compareTo(b.lessonOrder));
    return list;
  }

  @override
  Future<LessonModel> createAdminLesson({
    required int courseId,
    required String title,
    required String content,
    String? videoUrl,
  }) async {
    final list = courseService.lessonsByCourse.putIfAbsent(courseId, () => []);
    final created = LessonModel(
      id: 100 + list.length + 1,
      courseId: courseId,
      title: title,
      content: content,
      videoUrl: videoUrl,
      lessonOrder: list.length + 1,
    );
    list.add(created);
    return created;
  }

  @override
  Future<LessonModel> updateAdminLesson({
    required int lessonId,
    String? title,
    String? content,
    String? videoUrl,
    bool updateVideoUrl = false,
    int? position,
  }) async {
    for (final entry in courseService.lessonsByCourse.entries) {
      final list = entry.value;
      final idx = list.indexWhere((l) => l.id == lessonId);
      if (idx != -1) {
        final old = list[idx];
        final updated = old.copyWith(
          title: title ?? old.title,
          content: content ?? old.content,
          videoUrl: updateVideoUrl ? videoUrl : old.videoUrl,
          lessonOrder: position ?? old.lessonOrder,
        );
        list[idx] = updated;
        return updated;
      }
    }
    throw ApiException('Không tìm thấy bài học.', statusCode: 404);
  }

  @override
  Future<void> deleteAdminLesson(int lessonId) async {
    for (final entry in courseService.lessonsByCourse.entries) {
      final list = entry.value;
      list.removeWhere((l) => l.id == lessonId);
      for (int i = 0; i < list.length; i++) {
        list[i] = list[i].copyWith(lessonOrder: i + 1);
      }
    }
  }
}

// FakeCartService dùng riêng cho widget test Task 09 (ban đầu luôn trống)
class _FakeCartService extends CartService {
  final _FakeCourseService courseService;
  final List<int> cartCourseIds = [];
  bool shouldFailCheckout = false;

  _FakeCartService(this.courseService);

  @override
  Future<List<CourseModel>> getCart() async {
    return courseService.catalog
        .where((c) => cartCourseIds.contains(c.id))
        .toList();
  }

  @override
  Future<String> addToCart(int courseId) async {
    if (courseService.enrolledIds.contains(courseId)) {
      throw ApiException('Bạn đã đăng ký khóa học này rồi.', statusCode: 409);
    }
    if (cartCourseIds.contains(courseId)) {
      throw ApiException('Khóa học này đã có trong giỏ hàng.', statusCode: 409);
    }
    cartCourseIds.add(courseId);
    return 'Đã thêm khóa học vào giỏ hàng.';
  }

  @override
  Future<String> removeFromCart(int courseId) async {
    cartCourseIds.remove(courseId);
    return 'Đã xóa khóa học khỏi giỏ hàng.';
  }

  @override
  Future<List<int>> checkout({List<int>? courseIds}) async {
    if (shouldFailCheckout) {
      throw ApiException('Lỗi kết nối máy chủ thanh toán.', statusCode: 500);
    }
    final ids = courseIds ?? List<int>.from(cartCourseIds);
    final enrolledNow = <int>[];
    for (final id in ids) {
      if (cartCourseIds.contains(id) &&
          !courseService.enrolledIds.contains(id)) {
        courseService.enrolledIds.add(id);
        enrolledNow.add(id);
      }
      cartCourseIds.remove(id);
    }
    return enrolledNow;
  }
}

void main() {
  late AuthService originalAuthService;
  late CourseService originalCourseService;
  late LessonService originalLessonService;
  late CartService originalCartService;
  late _FakeAuthService fakeAuthService;
  late _FakeCourseService fakeCourseService;
  late _FakeLessonService fakeLessonService;
  late _FakeCartService fakeCartService;

  setUp(() {
    originalAuthService = AuthService.instance;
    originalCourseService = CourseService.instance;
    originalLessonService = LessonService.instance;
    originalCartService = CartService.instance;
    fakeAuthService = _FakeAuthService();
    fakeCourseService = _FakeCourseService();
    fakeLessonService = _FakeLessonService(fakeCourseService);
    fakeCartService = _FakeCartService(fakeCourseService);
    AuthService.instance = fakeAuthService;
    CourseService.instance = fakeCourseService;
    LessonService.instance = fakeLessonService;
    CartService.instance = fakeCartService;

    ApiClient.clearAuthToken();
    SampleData.currentUser = null;
    AppSettings.isDark = false;
    AppSettings.language = 'vi';
    AppSettings.fontSize = 'normal';
    AppSettings.notificationsEnabled = true;
    AppSettings.version.value = 0;
  });

  tearDown(() {
    AuthService.instance = originalAuthService;
    CourseService.instance = originalCourseService;
    LessonService.instance = originalLessonService;
    CartService.instance = originalCartService;
    ApiClient.clearAuthToken();
  });

  testWidgets('Mở app vào thẳng LoginScreen, không còn Splash và Dùng thử', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    expect(find.byType(StudySLogo), findsOneWidget);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Đăng nhập'), findsOneWidget);
    expect(find.text('Đăng ký ngay'), findsOneWidget);
    expect(find.text('Quên mật khẩu?'), findsOneWidget);

    expect(find.text('Dùng thử'), findsNothing);
    expect(find.text('Tài khoản mẫu (chạm để điền nhanh)'), findsNothing);
    expect(find.text('Bắt đầu học'), findsNothing);
  });

  testWidgets('Kiểm tra validate cơ bản trên LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pump();

    expect(find.text('Vui lòng nhập email'), findsOneWidget);
    expect(find.text('Vui lòng nhập mật khẩu'), findsOneWidget);
  });

  testWidgets('Đăng ký yêu cầu mật khẩu tối thiểu 8 ký tự và quay về Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.ensureVisible(find.text('Đăng ký ngay'));
    await tester.tap(find.text('Đăng ký ngay'));
    await tester.pumpAndSettle();

    // Thử mật khẩu dưới 8 ký tự
    await tester.enterText(find.byType(TextField).at(0), 'Nguyễn Thu An');
    await tester.enterText(find.byType(TextField).at(1), 'thuan@example.com');
    await tester.enterText(find.byType(TextField).at(2), '123456');
    await tester.enterText(find.byType(TextField).at(3), '123456');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Tạo tài khoản'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Tạo tài khoản'));
    await tester.pump();
    expect(find.text('Mật khẩu phải từ 8 ký tự trở lên.'), findsOneWidget);

    // Nhập mật khẩu hợp lệ 8+ ký tự -> quay về Login, không tự đăng nhập
    await tester.enterText(find.byType(TextField).at(2), 'password123');
    await tester.enterText(find.byType(TextField).at(3), 'password123');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Tạo tài khoản'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Tạo tài khoản'));
    await tester.pumpAndSettle();

    expect(fakeAuthService.registeredFullName, 'Nguyễn Thu An');
    expect(ApiClient.hasToken, isFalse);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
  });

  testWidgets('Đổi Sáng/Tối ở Settings cập nhật ngay khi quay lại Profile', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    // Đăng nhập Học viên
    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Sang tab Tài khoản -> bấm Cài đặt
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Cài đặt'));
    await tester.pumpAndSettle();

    // Bật Chế độ tối
    await tester.tap(find.text('Chế độ tối (Dark Mode)'));
    await tester.pumpAndSettle();

    // Quay lại trang Tài khoản
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Kiểm tra màu nền Scaffold, icon bánh răng và BottomNavigationBar đều là màu Tối
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold).last);
    expect(scaffold.backgroundColor, AppColors.darkBackground);

    final bottomNav = tester.widget<BottomNavigationBar>(
      find.byType(BottomNavigationBar),
    );
    expect(bottomNav.backgroundColor, AppColors.darkSurface);

    final gearIcon = tester.widget<Icon>(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.settings_outlined),
      ),
    );
    expect(gearIcon.color, AppColors.darkTextPrimary);
  });

  testWidgets('Mở trang Đổi mật khẩu, validate và lưu thành công', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();

    // Mở ChangePasswordScreen (không còn AlertDialog)
    await tester.ensureVisible(find.text('Đổi mật khẩu'));
    await tester.tap(find.text('Đổi mật khẩu'));
    await tester.pumpAndSettle();
    expect(find.text('Cập nhật mật khẩu mới'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    // Bấm Lưu khi trống -> hiện errorText
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Lưu mật khẩu'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Lưu mật khẩu'));
    await tester.pump();
    expect(find.text('Vui lòng nhập mật khẩu hiện tại'), findsOneWidget);

    // Nhập hợp lệ (>= 8 ký tự) và lưu -> quay lại Profile & hiện SnackBar
    await tester.enterText(find.byType(TextField).at(0), '12345678');
    await tester.enterText(find.byType(TextField).at(1), 'newpass123');
    await tester.enterText(find.byType(TextField).at(2), 'newpass123');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Lưu mật khẩu'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Lưu mật khẩu'));
    await tester.pumpAndSettle();

    expect(find.text('Đổi mật khẩu thành công'), findsOneWidget);
    expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
  });

  testWidgets('Đăng nhập tài khoản Admin mở Dashboard và Sidebar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'admin@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Tổng số khóa học'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('Admin Panel'), findsOneWidget);
    expect(find.text('Quản lý bài học'), findsOneWidget);
  });

  testWidgets('Luồng Task 03: Login -> Khóa học -> Chi tiết -> Đăng ký -> My Courses', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    // 1. Đăng nhập học viên
    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // 2. Thấy danh sách khóa học từ CourseService
    expect(find.text('Flutter API Thực Chiến'), findsOneWidget);
    expect(find.text('PostgreSQL Cơ Bản'), findsOneWidget);

    // 3. Mở chi tiết khóa học -> thấy bài học thật từ API
    await tester.ensureVisible(find.text('Flutter API Thực Chiến'));
    await tester.tap(find.text('Flutter API Thực Chiến'));
    await tester.pumpAndSettle();
    expect(find.text('Giới thiệu REST API'), findsOneWidget);
    expect(find.text('Gọi API với Dio'), findsOneWidget);

    // 4. Bấm Đăng ký -> thêm vào giỏ hàng (KHÔNG đăng ký ngay) -> mở Giỏ hàng
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    expect(fakeCourseService.enrolledIds.contains(1), isFalse);
    expect(find.text('Giỏ hàng (1)'), findsOneWidget);
    expect(find.text('299.000 đ'), findsNWidgets(2));

    // 5. Bấm Tiến hành thanh toán -> mở trang CheckoutScreen -> chọn MoMo -> Thanh toán ngay
    await tester.tap(find.text('Tiến hành thanh toán (1)'));
    await tester.pumpAndSettle();

    expect(find.text('Thanh toán'), findsOneWidget);
    expect(
      find.text(
        'Đây là bước thanh toán giả lập phục vụ đồ án, không phát sinh giao dịch tiền thật và không yêu cầu nhập thông tin thẻ.',
      ),
      findsNothing,
    );
    // Chưa chọn phương thức -> nút Thanh toán ngay bị khóa
    final payBtnBefore = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Thanh toán ngay • 299.000 đ'),
    );
    expect(payBtnBefore.onPressed, isNull);

    await tester.ensureVisible(find.text('MoMo'));
    await tester.tap(find.text('MoMo'));
    await tester.pumpAndSettle();
    expect(find.text('Đang chọn'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Thanh toán ngay • 299.000 đ'));
    await tester.pumpAndSettle();

    expect(fakeCourseService.enrolledIds.contains(1), isTrue);
    expect(fakeCartService.cartCourseIds, isEmpty);
    expect(find.text('Flutter API Thực Chiến'), findsOneWidget);
    expect(find.text('50% hoàn thành'), findsOneWidget);
    expect(find.text('1/2 bài'), findsOneWidget);
  });

  testWidgets('Luồng Task 04: Xem bài học thật, đánh dấu hoàn thành & cập nhật tiến độ', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    // Đăng nhập học viên
    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Vào chi tiết khóa 1 -> Đăng ký -> qua Giỏ hàng -> Thanh toán giả lập
    await tester.ensureVisible(find.text('Flutter API Thực Chiến'));
    await tester.tap(find.text('Flutter API Thực Chiến'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng ký'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiến hành thanh toán (1)'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('MoMo'));
    await tester.tap(find.text('MoMo'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Thanh toán ngay • 299.000 đ'));
    await tester.pumpAndSettle();

    // Mở lại chi tiết khóa 1 từ tab Của tôi
    await tester.tap(find.text('Flutter API Thực Chiến'));
    await tester.pumpAndSettle();

    // Mở bài 1 (URL không phải YouTube/MP4 -> hiện thông báo định dạng chưa hỗ trợ)
    await tester.ensureVisible(find.text('Giới thiệu REST API'));
    await tester.tap(find.text('Giới thiệu REST API'));
    await tester.pumpAndSettle();

    expect(find.text('Flutter API Thực Chiến'), findsOneWidget);
    expect(find.text('Nội dung thật từ Backend REST API.'), findsOneWidget);
    expect(find.text('https://example.com/videos/rest-01'), findsOneWidget);
    expect(find.text('Đã hoàn thành bài học'), findsOneWidget);

    // Bấm bài tiếp theo (bài 2, chưa hoàn thành, không có video_url)
    await tester.tap(find.text('Bài tiếp theo'));
    await tester.pumpAndSettle();

    expect(find.text('Hướng dẫn dùng Dio gửi JWT trong Header.'), findsOneWidget);
    expect(find.text('Bài học này không có video.'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Đánh dấu hoàn thành'), findsOneWidget);

    // Nhấn Đánh dấu hoàn thành -> gọi API 1 lần và đổi trạng thái
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đánh dấu hoàn thành'));
    await tester.pumpAndSettle();

    expect(fakeLessonService.completeCallCount, 1);
    expect(find.text('Đã hoàn thành bài học'), findsOneWidget);

    // Nhấn lại khi đã hoàn thành -> không gọi API lặp lại
    await tester.tap(find.text('Đã hoàn thành bài học'));
    await tester.pumpAndSettle();
    expect(fakeLessonService.completeCallCount, 1);

    // Quay lại Chi tiết -> My Courses -> tiến độ cập nhật 100% (2/2 bài)
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('2/2 đã hoàn thành'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Của tôi'));
    await tester.pumpAndSettle();

    expect(find.text('100% hoàn thành'), findsOneWidget);
    expect(find.text('2/2 bài'), findsOneWidget);
  });

  testWidgets('Task 05: Profile hiển thị user thật, thống kê 0 khi trống, lỗi & Retry', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    // Đăng nhập học viên (chưa đăng ký khóa nào)
    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Sang Profile: thấy họ tên, @username, email, role và thống kê 0 / 0
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();

    expect(find.text('Nguyễn Minh Anh'), findsOneWidget);
    expect(find.text('@hocvien'), findsOneWidget);
    expect(find.text('hocvien@slearning.vn'), findsNWidgets(2));
    expect(find.text('Học viên'), findsNWidgets(2));
    expect(find.text('0'), findsNWidgets(2));

    // Giả lập có 2 khóa học đã đăng ký với tổng 2 bài đã xong (khóa 1: 1, khóa 2: 1)
    fakeCourseService.lessonsByCourse[2] = [
      LessonModel(
        id: 21,
        courseId: 2,
        title: 'Bài PG 1',
        content: '',
        lessonOrder: 1,
      ),
    ];
    fakeCourseService.enrolledIds.addAll({1, 2});
    fakeCourseService.completedLessonIds.addAll({11, 21});

    // Chuyển tab sang Khóa học rồi quay lại Tài khoản -> thống kê tự cập nhật đúng: 2 khóa, 2 bài đã hoàn thành
    await tester.tap(find.text('Khóa học'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsNWidgets(2));

    // Giả lập lỗi API khi mở lại tab Tài khoản -> hiện lỗi + '—', không giả vờ bằng 0
    fakeCourseService.shouldFailMyCourses = true;
    await tester.tap(find.text('Khóa học'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();
    expect(find.text('Không thể kết nối máy chủ.'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));

    // Hết lỗi và bấm Thử lại -> tải lại thành công
    fakeCourseService.shouldFailMyCourses = false;
    await tester.tap(find.text('Thử lại'));
    await tester.pumpAndSettle();
    expect(find.text('Không thể kết nối máy chủ.'), findsNothing);
    expect(find.text('2'), findsNWidgets(2));
  });

  testWidgets('Task 05: Logout xóa JWT, xóa user và không quay lại bằng Back', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(ApiClient.hasToken, isTrue);

    await tester.tap(find.text('Tài khoản'));
    await tester.pumpAndSettle();

    // Ẩn SnackBar "Đăng nhập thành công" để không che nút Đăng xuất ở đáy màn hình test
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).last))
        .clearSnackBars();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Đăng xuất'));
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();

    // Xác nhận trong AlertDialog
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(ElevatedButton, 'Đăng xuất'),
      ),
    );
    await tester.pumpAndSettle();

    expect(ApiClient.hasToken, isFalse);
    expect(SampleData.currentUser, isNull);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  test('Task 09 & 10: VideoUrlHelper nhận diện đúng 4 dạng YouTube, MP4 và URL trống/không hỗ trợ', () {
    final yt = VideoUrlHelper.parse('https://www.youtube.com/watch?v=dQw4w9WgXcQ');
    expect(yt.type, LessonVideoType.youtube);
    expect(yt.youtubeEmbedUrl, 'https://www.youtube.com/embed/dQw4w9WgXcQ?rel=0');

    final ytShort = VideoUrlHelper.parse('https://youtu.be/abcDEF12345');
    expect(ytShort.type, LessonVideoType.youtube);
    expect(ytShort.youtubeEmbedUrl, 'https://www.youtube.com/embed/abcDEF12345?rel=0');

    final ytEmbed = VideoUrlHelper.parse('https://www.youtube.com/embed/xyz98765432');
    expect(ytEmbed.type, LessonVideoType.youtube);
    expect(ytEmbed.youtubeEmbedUrl, 'https://www.youtube.com/embed/xyz98765432?rel=0');

    final ytShorts = VideoUrlHelper.parse('https://www.youtube.com/shorts/shortID1234');
    expect(ytShorts.type, LessonVideoType.youtube);
    expect(ytShorts.youtubeEmbedUrl, 'https://www.youtube.com/embed/shortID1234?rel=0');

    final mp4 = VideoUrlHelper.parse('https://example.com/video/intro.mp4');
    expect(mp4.type, LessonVideoType.mp4);

    final empty = VideoUrlHelper.parse(null);
    expect(empty.type, LessonVideoType.empty);

    final unsupported = VideoUrlHelper.parse('https://example.com/lesson-page');
    expect(unsupported.type, LessonVideoType.unsupported);
  });

  testWidgets('Task 10: Lọc chủ đề từ API, hiện số bài học thật & bỏ lọc', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Có đủ chip chủ đề lấy từ API và hiển thị số bài học thật
    expect(find.text('Frontend'), findsOneWidget);
    expect(find.text('Backend'), findsOneWidget);
    expect(find.text('Mobile'), findsWidgets);
    expect(find.text('2 bài học'), findsOneWidget);

    // Chọn chip Mobile -> chỉ còn khóa Mobile
    await tester.tap(find.text('Mobile').first);
    await tester.pumpAndSettle();
    expect(find.text('Flutter API Thực Chiến'), findsOneWidget);
    expect(find.text('PostgreSQL Cơ Bản'), findsNothing);

    // Bấm Bỏ lọc -> hiện lại toàn bộ khóa học
    await tester.tap(find.text('Bỏ lọc'));
    await tester.pumpAndSettle();
    expect(find.text('PostgreSQL Cơ Bản'), findsOneWidget);
  });

  testWidgets('Task 10: Đơn 0đ dùng chung CheckoutScreen, không cần chọn phương thức & giữ giỏ khi API lỗi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Chọn khóa miễn phí (id = 2) -> Đăng ký -> Giỏ hàng -> Tiến hành thanh toán
    await tester.ensureVisible(find.text('PostgreSQL Cơ Bản'));
    await tester.tap(find.text('PostgreSQL Cơ Bản'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng ký ngay'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tiến hành thanh toán (1)'));
    await tester.pumpAndSettle();

    // Dùng chung giao diện CheckoutScreen (có đủ phương thức thanh toán),
    // hiển thị tổng tiền 0đ và bấm được ngay "Thanh toán ngay • 0đ" mà không bắt chọn phương thức
    expect(find.text('Thanh toán'), findsOneWidget);
    expect(find.text('0đ'), findsOneWidget);
    expect(find.text('PHƯƠNG THỨC THANH TOÁN'), findsOneWidget);
    expect(find.text('MoMo'), findsOneWidget);
    expect(find.text('Chuyển khoản ngân hàng'), findsOneWidget);
    expect(find.text('Thẻ ngân hàng'), findsOneWidget);

    // Giả lập lỗi API checkout -> giỏ hàng phải được giữ nguyên
    fakeCartService.shouldFailCheckout = true;
    await tester.tap(find.widgetWithText(ElevatedButton, 'Thanh toán ngay • 0đ'));
    await tester.pumpAndSettle();

    expect(fakeCartService.cartCourseIds, contains(2));
    expect(fakeCourseService.enrolledIds.contains(2), isFalse);
    expect(find.text('Thanh toán'), findsOneWidget);

    // Thử lại khi API thành công -> đăng ký xong và xóa giỏ
    fakeCartService.shouldFailCheckout = false;
    await tester.tap(find.widgetWithText(ElevatedButton, 'Thanh toán ngay • 0đ'));
    await tester.pumpAndSettle();

    expect(fakeCourseService.enrolledIds.contains(2), isTrue);
    expect(fakeCartService.cartCourseIds, isEmpty);
  });

  testWidgets('Task 09: Giỏ hàng trống ban đầu, thêm & xóa khóa học thật', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'hocvien@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Giỏ hàng ban đầu phải trống (SampleData.cartIds rỗng)
    expect(SampleData.cartIds, isEmpty);
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).first);
    await tester.pumpAndSettle();
    expect(find.text('Giỏ hàng đang trống'), findsOneWidget);

    // Quay lại danh sách, thêm khóa 1 qua nút Đăng ký ở trang chi tiết -> xóa khỏi giỏ
    await tester.tap(find.text('Khám phá khóa học'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Flutter API Thực Chiến'));
    await tester.tap(find.text('Flutter API Thực Chiến'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng ký'));
    await tester.pumpAndSettle();

    expect(find.text('Giỏ hàng (1)'), findsOneWidget);
    await tester.tap(find.byTooltip('Xóa'));
    await tester.pumpAndSettle();
    expect(find.text('Giỏ hàng đang trống'), findsOneWidget);
    expect(fakeCartService.cartCourseIds, isEmpty);
  });

  testWidgets('Admin: Quản lý khóa học tải từ API, thêm, sửa và ẩn (Archive)', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    // 1. Đăng nhập tài khoản Admin
    await tester.enterText(find.byType(TextField).at(0), 'admin@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // 2. Mở trang Quản lý khóa học
    await tester.tap(find.text('Quản lý khóa học'));
    await tester.pumpAndSettle();

    expect(find.text('Flutter API Thực Chiến'), findsOneWidget);
    expect(find.text('PostgreSQL Cơ Bản'), findsOneWidget);

    // 3. Thêm khóa học mới -> gọi createAdminCourse và tự reload danh sách
    await tester.tap(find.text('Thêm mới'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'Khóa học Admin Test');
    await tester.enterText(find.byType(TextField).at(2), 'Mô tả ngắn cho khóa test.');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Lưu khóa học'));
    await tester.pumpAndSettle();

    expect(find.text('Khóa học Admin Test'), findsOneWidget);

    // 4. Sửa khóa học vừa tạo
    await tester.tap(find.text('Sửa').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(1), 'Khóa học Admin Đã Sửa');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Lưu thay đổi'));
    await tester.pumpAndSettle();

    expect(find.text('Khóa học Admin Đã Sửa'), findsOneWidget);

    // 5. Ẩn (archive) khóa học vừa sửa -> chuyển trạng thái sang Lưu trữ
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(ElevatedButton, 'Ẩn khóa học'),
      ),
    );
    await tester.pumpAndSettle();

    expect(fakeCourseService.catalog.first.status, 'Archived');
  });

  testWidgets('Admin: Đăng xuất từ Sidebar xóa JWT, xóa user và quay về Login', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'admin@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(ApiClient.hasToken, isTrue);

    // Mở Sidebar Drawer và bấm Đăng xuất
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đăng xuất'));
    await tester.pumpAndSettle();

    // Xác nhận trong AlertDialog
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(ElevatedButton, 'Đăng xuất'),
      ),
    );
    await tester.pumpAndSettle();

    expect(ApiClient.hasToken, isFalse);
    expect(SampleData.currentUser, isNull);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
  });

  testWidgets('Admin: Quản lý bài học tải từ API, đổi khóa học, thêm, sửa và xóa bài', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SlearningApp());

    await tester.enterText(find.byType(TextField).at(0), 'admin@slearning.vn');
    await tester.enterText(find.byType(TextField).at(1), '12345678');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    // Mở Sidebar -> Quản lý bài học
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quản lý bài học'));
    await tester.pumpAndSettle();

    // Không còn ghi chú dữ liệu mẫu cục bộ; hiển thị bài học thật của khóa 1
    expect(
      find.text('Dữ liệu mẫu cục bộ (chưa đồng bộ API bài học Admin).'),
      findsNothing,
    );
    expect(find.text('Giới thiệu REST API'), findsOneWidget);
    expect(find.text('Gọi API với Dio'), findsOneWidget);

    // Thêm bài học mới vào khóa 1
    await tester.tap(find.text('Thêm bài'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Bài học Admin Mới');
    await tester.enterText(
      find.byType(TextField).at(1),
      'https://www.youtube.com/watch?v=AzmdwZ6e_aM',
    );
    await tester.enterText(find.byType(TextField).at(2), 'Nội dung bài học mới.');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Thêm bài học'));
    await tester.pumpAndSettle();

    expect(find.text('Bài học Admin Mới'), findsOneWidget);

    // Sửa bài học mới tạo (bài cuối)
    await tester.ensureVisible(find.text('Chỉnh sửa').last);
    await tester.tap(find.text('Chỉnh sửa').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Bài học Admin Đã Sửa');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Lưu thay đổi'));
    await tester.pumpAndSettle();

    expect(find.text('Bài học Admin Đã Sửa'), findsOneWidget);

    // Xóa bài học vừa sửa
    await tester.ensureVisible(find.text('Xóa bài học').last);
    await tester.tap(find.text('Xóa bài học').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(ElevatedButton, 'Xóa'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bài học Admin Đã Sửa'), findsNothing);
  });
}

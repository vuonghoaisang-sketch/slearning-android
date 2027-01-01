import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:slearning_mobile/constants/app_colors.dart';
import 'package:slearning_mobile/constants/app_styles.dart';
import 'package:slearning_mobile/data/sample_data.dart';
import 'package:slearning_mobile/main.dart';
import 'package:slearning_mobile/models/course_model.dart';
import 'package:slearning_mobile/models/lesson_model.dart';
import 'package:slearning_mobile/models/user_model.dart';
import 'package:slearning_mobile/screens/admin/admin_course_management_screen.dart';
import 'package:slearning_mobile/screens/admin/admin_lesson_management_screen.dart';
import 'package:slearning_mobile/screens/admin_dashboard_screen.dart';
import 'package:slearning_mobile/screens/change_password_screen.dart';
import 'package:slearning_mobile/screens/checkout_screen.dart';
import 'package:slearning_mobile/screens/course_detail_screen.dart';
import 'package:slearning_mobile/screens/lesson_screen.dart';
import 'package:slearning_mobile/screens/login_screen.dart';
import 'package:slearning_mobile/screens/main_nav_screen.dart';
import 'package:slearning_mobile/screens/register_screen.dart';
import 'package:slearning_mobile/screens/settings_screen.dart';
import 'package:slearning_mobile/services/api_client.dart';
import 'package:slearning_mobile/services/auth_service.dart';
import 'package:slearning_mobile/services/cart_service.dart';
import 'package:slearning_mobile/services/course_service.dart';
import 'package:slearning_mobile/services/lesson_service.dart';

class _AuditAuthService extends AuthService {
  @override
  Future<UserModel> getMe() async {
    return SampleData.currentUser ??
        UserModel(
          id: 1,
          username: 'minhanh',
          fullName: 'Nguyễn Minh Anh',
          email: 'hocvien@slearning.vn',
          role: 'USER',
        );
  }
}

class _AuditCourseService extends CourseService {
  final sampleCourses = [
    CourseModel(
      id: 1,
      title: 'Lập trình Flutter cơ bản đến nâng cao cho Android',
      description: 'Xây dựng ứng dụng học trực tuyến Slearning với màu đơn sắc.',
      topic: 'Mobile',
      price: 299000,
      tags: ['mobile', 'uiux'],
      totalLessons: 4,
      completedLessons: 2,
      progressPercent: 50,
    ),
    CourseModel(
      id: 2,
      title: 'Xây dựng REST API với Flask & PostgreSQL',
      description: 'Tạo backend chuẩn chỉnh, bảo mật JWT và phân quyền USER/ADMIN.',
      topic: 'Backend',
      price: 0,
      tags: ['backend', 'database'],
      totalLessons: 3,
      completedLessons: 1,
      progressPercent: 33,
    ),
  ];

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
  }) async =>
      sampleCourses;

  @override
  Future<CourseDetailData> getCourseDetail(int courseId) async =>
      CourseDetailData(
        course: sampleCourses.first,
        lessons: [
          LessonModel(
            id: 11,
            courseId: 1,
            title: 'Giới thiệu Flutter và cấu trúc dự án Slearning',
            content: 'Nội dung bài học mẫu phục vụ kiểm tra giao diện responsive.',
            videoUrl: 'https://example.com/videos/flutter-01',
            lessonOrder: 1,
            isCompleted: true,
          ),
          LessonModel(
            id: 12,
            courseId: 1,
            title: 'Xây dựng giao diện Responsive với LayoutBuilder',
            content: 'Nội dung bài 2.',
            lessonOrder: 2,
          ),
        ],
      );

  @override
  Future<List<CourseModel>> getMyCourses() async => sampleCourses;

  @override
  Future<List<CourseModel>> getAdminCourses({
    int page = 1,
    int perPage = 50,
  }) async =>
      sampleCourses;
}

class _AuditCartService extends CartService {
  @override
  Future<List<CourseModel>> getCart() async => [];
}

class _AuditLessonService extends LessonService {
  @override
  Future<LessonModel> getLessonDetail(int lessonId) async => LessonModel(
        id: lessonId,
        courseId: 1,
        title: 'Giới thiệu Flutter và cấu trúc dự án Slearning',
        content: 'Nội dung bài học mẫu phục vụ kiểm tra giao diện responsive.',
        videoUrl: 'https://example.com/videos/flutter-01',
        lessonOrder: 1,
      );

  @override
  Future<List<LessonModel>> getAdminLessons(int courseId) async => [
        LessonModel(
          id: 11,
          courseId: courseId,
          title: 'Giới thiệu Flutter và cấu trúc dự án Slearning',
          content: 'Nội dung bài học mẫu phục vụ kiểm tra giao diện responsive.',
          videoUrl: 'https://www.youtube.com/watch?v=AzmdwZ6e_aM',
          lessonOrder: 1,
        ),
        LessonModel(
          id: 12,
          courseId: courseId,
          title: 'Xây dựng giao diện Responsive với LayoutBuilder',
          content: 'Nội dung bài 2.',
          lessonOrder: 2,
        ),
      ];
}

Widget _wrapScreen(Widget screen, bool isDark) {
  final app = const SlearningApp();
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: isDark ? AppColors.darkPrimary : AppColors.primary,
        onPrimary: Colors.white,
        secondary: isDark ? AppColors.darkPrimaryDark : AppColors.primaryDark,
        onSecondary: Colors.white,
        error: isDark ? AppColors.darkDanger : AppColors.danger,
        onError: Colors.white,
        surface: isDark ? AppColors.darkSurface : AppColors.surface,
        onSurface: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
      ),
      scaffoldBackgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
    ),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(AppSettings.fontScale),
      ),
      child: child ?? const SizedBox.shrink(),
    ),
    home: screen,
  );
  // keep analyzer happy
  // ignore: dead_code
  return app;
}

void main() {
  late AuthService origAuth;
  late CourseService origCourse;
  late LessonService origLesson;
  late CartService origCart;

  setUp(() {
    origAuth = AuthService.instance;
    origCourse = CourseService.instance;
    origLesson = LessonService.instance;
    origCart = CartService.instance;
    AuthService.instance = _AuditAuthService();
    CourseService.instance = _AuditCourseService();
    LessonService.instance = _AuditLessonService();
    CartService.instance = _AuditCartService();
    ApiClient.setAuthToken('audit-token');
    SampleData.currentUser = UserModel(
      id: 1,
      username: 'minhanh',
      fullName: 'Nguyễn Minh Anh',
      email: 'hocvien@slearning.vn',
      role: 'USER',
    );
    AppSettings.language = 'vi';
    AppSettings.fontSize = 'normal';
  });

  tearDown(() {
    AuthService.instance = origAuth;
    CourseService.instance = origCourse;
    LessonService.instance = origLesson;
    CartService.instance = origCart;
    ApiClient.clearAuthToken();
  });

  final viewports = <String, Size>{
    'phone_small_360x640': const Size(360, 640),
    'phone_normal_390x844': const Size(390, 844),
    'chrome_desktop_1280x800': const Size(1280, 800),
  };

  for (final entry in viewports.entries) {
    for (final isDark in [false, true]) {
      final mode = isDark ? 'dark' : 'light';
      testWidgets('UI audit ${entry.key} ($mode, large font)', (tester) async {
        AppSettings.isDark = isDark;
        AppSettings.fontSize = 'large';
        tester.view.physicalSize = entry.value;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final course = _AuditCourseService().sampleCourses.first;
        final lesson = LessonModel(
          id: 11,
          courseId: 1,
          title: 'Giới thiệu Flutter và cấu trúc dự án Slearning',
          content: 'Nội dung mẫu.',
          videoUrl: 'https://example.com/videos/flutter-01',
          lessonOrder: 1,
        );

        final screens = <String, Widget>{
          'LoginScreen': const LoginScreen(),
          'RegisterScreen': const RegisterScreen(),
          'MainNavScreen_Courses': const MainNavScreen(initialIndex: 0),
          'MainNavScreen_MyCourses': const MainNavScreen(initialIndex: 1),
          'MainNavScreen_Profile': const MainNavScreen(initialIndex: 2),
          'CourseDetailScreen': CourseDetailScreen(course: course),
          'CheckoutScreen': CheckoutScreen(
            courses: _AuditCourseService().sampleCourses,
          ),
          'LessonScreen': LessonScreen(
            lesson: lesson,
            courseLessons: [lesson],
            courseTitle: course.title,
          ),
          'SettingsScreen': const SettingsScreen(),
          'ChangePasswordScreen': const ChangePasswordScreen(),
          'AdminDashboardScreen': const AdminDashboardScreen(),
          'AdminCourseManagementScreen': const AdminCourseManagementScreen(),
          'AdminLessonManagementScreen': const AdminLessonManagementScreen(),
        };

        final failures = <String>[];
        for (final screenEntry in screens.entries) {
          final errors = <FlutterErrorDetails>[];
          final prevOnError = FlutterError.onError;
          FlutterError.onError = (details) => errors.add(details);

          await tester.pumpWidget(_wrapScreen(screenEntry.value, isDark));
          await tester.pumpAndSettle();

          FlutterError.onError = prevOnError;
          for (final err in errors) {
            final full = err.toString();
            final locMatch = RegExp(r'slearning-android[\\/].+\.dart:\d+:\d+').firstMatch(full);
            final loc = locMatch != null ? locMatch.group(0)!.split(RegExp(r'lib[\\/]')).last : '';
            failures.add('${screenEntry.key}: ${err.exceptionAsString().split('\n').first} @ $loc');
          }
        }

        expect(failures, isEmpty, reason: failures.join('\n'));
      });
    }
  }
}

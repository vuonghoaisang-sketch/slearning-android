import 'package:flutter/foundation.dart' show kIsWeb;

// File quản lý địa chỉ Flask REST API dùng chung (trong repo slearning-web).
// Khi đổi địa chỉ server Flask, chỉ cần sửa duy nhất tại file này.
class ApiConfig {
  // Tự động chọn baseUrl phù hợp từng môi trường:
  // - Chrome (Web): http://127.0.0.1:5000/api
  // - Android Emulator: http://10.0.2.2:5000/api
  // (Nếu chạy trên điện thoại thật cùng Wi-Fi, đổi địa chỉ Android thành IP LAN máy tính.)
  static String get baseUrl =>
      kIsWeb ? 'http://127.0.0.1:5000/api' : 'http://10.0.2.2:5000/api';

  // Các đường dẫn API của Flask Backend
  static const String health = '/health';
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String changePassword = '/auth/change-password';
  static const String courses = '/courses';
  static const String courseTopics = '/courses/topics';
  static const String adminCourses = '/admin/courses';
  static const String myCourses = '/my-courses';
  static const String cart = '/cart';
  static const String cartCheckout = '/cart/checkout';

  static String courseDetail(int courseId) => '/courses/$courseId';
  static String adminCourseDetail(int courseId) => '/admin/courses/$courseId';
  static String adminCourseLessons(int courseId) =>
      '/admin/courses/$courseId/lessons';
  static String adminLessonDetail(int lessonId) => '/admin/lessons/$lessonId';
  static String enrollCourse(int courseId) => '/courses/$courseId/enroll';
  static String removeCartItem(int courseId) => '/cart/$courseId';
  static String lessonDetail(int lessonId) => '/lessons/$lessonId';
  static String completeLesson(int lessonId) => '/lessons/$lessonId/complete';
}

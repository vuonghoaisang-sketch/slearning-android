import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import 'course_list_screen.dart';
import 'my_courses_screen.dart';
import 'profile_screen.dart';

// ===============================================================
// MÀN HÌNH KHUNG HỌC VIÊN (MainNavScreen)
// Chứa BottomNavigationBar 3 tab (Khóa học | Của tôi | Tài khoản)
// Dùng AppColors.of(context) để BottomNavigationBar tự đổi màu Sáng / Tối ngay lập tức
// ===============================================================
class MainNavScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainNavScreen> createState() => _MainNavScreenState();
}

class _MainNavScreenState extends State<MainNavScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _refresh() {
    setState(() {});
  }

  void _goToTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Đọc bảng màu động từ Theme.of(context)
    final colors = AppColors.of(context);

    final pages = [
      CourseListScreen(
        onDataChanged: _refresh,
        onOpenProfile: () => _goToTab(2),
      ),
      MyCoursesScreen(
        onExploreCourses: () => _goToTab(0),
        onDataChanged: _refresh,
      ),
      ProfileScreen(onDataChanged: _refresh),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: pages[_currentIndex],

      // FOOTER: Thanh điều hướng đáy 3 tab đồng bộ màu Sáng / Tối
      bottomNavigationBar: Container(
        height: AppStyles.bottomNavHeight,
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(
            top: BorderSide(
              color: colors.border,
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _goToTab,
          elevation: 0,
          backgroundColor: colors.surface,
          selectedItemColor: colors.primary,
          unselectedItemColor: colors.textMuted,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.menu_book_outlined, size: 22),
              activeIcon: const Icon(Icons.menu_book_rounded, size: 22),
              label: AppSettings.tr('Khóa học', 'Courses'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.video_library_outlined, size: 22),
              activeIcon: const Icon(Icons.video_library_rounded, size: 22),
              label: AppSettings.tr('Của tôi', 'My courses'),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline, size: 22),
              activeIcon: const Icon(Icons.person, size: 22),
              label: AppSettings.tr('Tài khoản', 'Profile'),
            ),
          ],
        ),
      ),
    );
  }
}

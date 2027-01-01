import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../data/sample_data.dart';
import '../../services/auth_service.dart';
import '../../screens/admin/admin_course_management_screen.dart';
import '../../screens/admin/admin_lesson_management_screen.dart';
import '../../screens/admin_dashboard_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/settings_screen.dart';
import '../study_s_logo.dart';

// ===============================================================
// WIDGET DÙNG CHUNG: SIDEBAR DRAWER CHO CẢ 4 TRANG ADMIN
// Chuyển trực tiếp từ renderAdminSidebarDrawer() trong file HTML
// ===============================================================
class AdminSidebar extends StatelessWidget {
  // Định danh trang đang mở: 'dashboard' | 'courses' | 'lessons' | 'settings'
  final String activeRoute;

  const AdminSidebar({
    super.key,
    required this.activeRoute,
  });

  // Hộp thoại xác nhận đăng xuất (dùng rootNavigator để không bị mất context khi đóng Drawer)
  Future<void> _confirmLogout(NavigatorState rootNavigator) async {
    final hostContext = rootNavigator.context;
    if (!hostContext.mounted) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: hostContext,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppSettings.tr('Đăng xuất tài khoản?', 'Sign out?')),
          content: Text(
            AppSettings.tr(
              'Bạn sẽ quay về màn hình Đăng nhập và có thể đăng nhập lại bất cứ lúc nào.',
              'You will return to Sign in and can log back in anytime.',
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
                backgroundColor: AppColors.of(dialogContext).danger,
                foregroundColor: Colors.white,
              ),
              child: Text(AppSettings.tr('Đăng xuất', 'Sign out')),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    // Xóa JWT khỏi ApiClient và xóa người dùng hiện tại qua AuthService.logout()
    AuthService.instance.logout();

    // Điều hướng về LoginScreen và xóa sạch toàn bộ stack Admin (không thể bấm Back quay lại)
    rootNavigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );

    final nextContext = rootNavigator.context;
    if (nextContext.mounted) {
      showAppSnackBar(
        nextContext,
        AppSettings.tr('Đã đăng xuất tài khoản', 'Signed out'),
      );
    }
  }

  // Điều hướng tới trang Admin được chọn trong Sidebar
  void _navigate(BuildContext context, String routeId) {
    Navigator.pop(context); // Đóng Drawer trước
    if (routeId == activeRoute) {
      return;
    }

    Widget target;
    if (routeId == 'dashboard') {
      target = const AdminDashboardScreen();
    } else if (routeId == 'courses') {
      target = const AdminCourseManagementScreen();
    } else if (routeId == 'lessons') {
      target = const AdminLessonManagementScreen();
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const SettingsScreen()),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => target),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final adminUser = SampleData.currentUser;
    final adminName = adminUser?.fullName ?? 'Trần Quốc Bảo';
    final adminEmail = adminUser?.email ?? 'admin@slearning.vn';
    final adminInitial = adminUser?.initial ?? 'B';

    // Danh sách 4 mục menu giống hệt bản HTML
    final items = [
      _SidebarItemData(
        id: 'dashboard',
        label: 'Dashboard',
        icon: Icons.dashboard_outlined,
      ),
      _SidebarItemData(
        id: 'courses',
        label: AppSettings.tr('Quản lý khóa học', 'Course Management'),
        icon: Icons.menu_book_rounded,
      ),
      _SidebarItemData(
        id: 'lessons',
        label: AppSettings.tr('Quản lý bài học', 'Lesson Management'),
        icon: Icons.video_library_outlined,
      ),
      _SidebarItemData(
        id: 'settings',
        label: AppSettings.tr('Cài đặt ứng dụng', 'Settings'),
        icon: Icons.settings_outlined,
      ),
    ];

    return Drawer(
      // Chiều rộng Sidebar gọn gàng (260px khớp 252px trong HTML)
      width: 260,
      // Màu nền Sidebar
      backgroundColor: AppColors.surfaceOf(isDark),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===============================
            // HEADER SIDEBAR (Logo Study-S + Admin Panel + Nút đóng)
            // ===============================
            Container(
              // Padding bên trong Header Sidebar
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                border: Border(
                  // Đường viền đáy ngăn cách
                  bottom: BorderSide(
                    color: AppColors.borderOf(isDark),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  const StudySLogo(size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Slearning',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryOf(isDark),
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoftOf(isDark),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            'Admin Panel',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryOf(isDark),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: AppSettings.tr('Đóng menu', 'Close menu'),
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      size: 20,
                      color: AppColors.textMutedOf(isDark),
                    ),
                  ),
                ],
              ),
            ),

            // ===============================
            // THẺ THÔNG TIN TÀI KHOẢN ADMIN
            // ===============================
            Container(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                // Màu nền hộp thông tin Admin
                color: AppColors.backgroundOf(isDark),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.borderOf(isDark),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  // Avatar tròn chứa chữ cái đầu
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primaryOf(isDark),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      adminInitial,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          adminName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryOf(isDark),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          adminEmail,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMutedOf(isDark),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ===============================
            // BODY SIDEBAR (DANH MỤC ĐIỀU HƯỚNG)
            // ===============================
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 6),
                    child: Text(
                      AppSettings.tr('ĐIỀU HƯỚNG QUẢN TRỊ', 'ADMIN MENU'),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: AppColors.textMutedOf(isDark),
                      ),
                    ),
                  ),
                  for (final item in items)
                    _buildMenuTile(
                      context: context,
                      item: item,
                      isActive: activeRoute == item.id,
                      isDark: isDark,
                    ),
                ],
              ),
            ),

            // ===============================
            // FOOTER SIDEBAR (NÚT ĐĂNG XUẤT)
            // ===============================
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: AppColors.borderOf(isDark),
                    width: 1,
                  ),
                ),
              ),
              child: SizedBox(
                height: 42,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Lấy rootNavigator TRƯỚC khi đóng Drawer để dialog & pushAndRemoveUntil luôn chạy ổn định
                    final rootNavigator = Navigator.of(
                      context,
                      rootNavigator: true,
                    );
                    Navigator.pop(context);
                    _confirmLogout(rootNavigator);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.dangerSoftOf(isDark),
                    foregroundColor: AppColors.dangerOf(isDark),
                    elevation: 0,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: Icon(
                    Icons.logout,
                    size: 19,
                    color: AppColors.dangerOf(isDark),
                  ),
                  label: Text(
                    AppSettings.tr('Đăng xuất', 'Sign out'),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.dangerOf(isDark),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Tạo từng dòng menu trong Sidebar (có vạch tím bên trái khi đang active)
  Widget _buildMenuTile({
    required BuildContext context,
    required _SidebarItemData item,
    required bool isActive,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: InkWell(
        onTap: () => _navigate(context, item.id),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          // Chiều cao mỗi dòng menu
          height: 42,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            // Nền tím nhạt nếu đang ở trang này
            color: isActive
                ? AppColors.primarySoftOf(isDark)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              // Thanh nhấn tím 3.5px sát mép trái khi active
              Container(
                width: 3.5,
                height: 26,
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.primaryOf(isDark)
                      : Colors.transparent,
                  borderRadius: const BorderRadius.horizontal(
                    right: Radius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Icon(
                item.icon,
                size: 19,
                color: isActive
                    ? AppColors.primaryOf(isDark)
                    : AppColors.textSecondaryOf(isDark),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    color: isActive
                        ? AppColors.primaryOf(isDark)
                        : AppColors.textSecondaryOf(isDark),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarItemData {
  final String id;
  final String label;
  final IconData icon;

  const _SidebarItemData({
    required this.id,
    required this.label,
    required this.icon,
  });
}

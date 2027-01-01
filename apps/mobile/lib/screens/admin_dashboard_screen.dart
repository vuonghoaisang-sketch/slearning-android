import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../widgets/admin/admin_sidebar.dart';
import '../widgets/admin/statistic_card.dart';
import 'admin/admin_course_management_screen.dart';
import 'course_form_screen.dart';
import 'settings_screen.dart';

// ===============================================================
// MÀN HÌNH ADMIN DASHBOARD (TỔNG QUAN)
// Chuyển trung thực từ renderAdminScreen() trong file HTML preview:
// - AppBar: Nút mở Sidebar Drawer | Tiêu đề + mô tả | Cài đặt | Avatar
// - Banner chào mừng Admin màu tím đơn sắc + 2 nút nhanh
// - Lưới 2x2 gồm 4 StatisticCard dùng chung
// ===============================================================
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Future<void> _openAddCourse() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const CourseFormScreen()),
    );
    if (!mounted) return;
    setState(() {});
  }

  void _openCourseManagement() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminCourseManagementScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final adminUser = SampleData.currentUser;
    final adminName = adminUser?.fullName ?? 'Trần Quốc Bảo';
    final adminInitial = adminUser?.initial ?? 'B';

    final totalCourses = SampleData.courses.length;
    final totalLessons = SampleData.lessons.length;
    final totalEnrollments = SampleData.getTotalEnrollments();
    final totalRevenue = SampleData.getTotalRevenue();

    return Scaffold(
      // Sidebar Drawer dùng chung cho cả 4 trang Admin
      drawer: const AdminSidebar(activeRoute: 'dashboard'),

      // ===============================
      // HEADER ADMIN DASHBOARD
      // ===============================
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
              'Dashboard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimaryOf(isDark),
                height: 1.15,
              ),
            ),
            Text(
              AppSettings.tr(
                'Tổng quan hệ thống Slearning',
                'Slearning overview',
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
          IconButton(
            tooltip: AppSettings.tr('Cài đặt', 'Settings'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
            icon: Icon(
              Icons.settings_outlined,
              size: 24,
              color: AppColors.textSecondaryOf(isDark),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Builder(
              builder: (scaffoldContext) => InkWell(
                onTap: () => Scaffold.of(scaffoldContext).openDrawer(),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryOf(isDark),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    adminInitial,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // BODY ADMIN DASHBOARD (Responsive: maxWidth 1120px, 4 cột trên Chrome / 2x2 trên mobile)
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;
            final card1 = StatisticCard(
              label: AppSettings.tr('Tổng số khóa học', 'Total courses'),
              value: '$totalCourses',
              icon: Icons.menu_book_rounded,
              iconColor: AppColors.primaryOf(isDark),
              iconBackgroundColor: AppColors.primarySoftOf(isDark),
              badgeText: '$totalLessons ${AppSettings.tr('bài', 'les.')}',
              badgeColor: AppColors.primaryOf(isDark),
              onTap: _openCourseManagement,
            );
            final card2 = StatisticCard(
              label: AppSettings.tr('Tổng số học viên', 'Total students'),
              value: '${SampleData.totalStudentsCount}',
              icon: Icons.people_outline,
              iconColor: AppColors.primaryOf(isDark),
              iconBackgroundColor: AppColors.primarySoftOf(isDark),
              badgeText: '+12%',
              badgeColor: AppColors.successOf(isDark),
            );
            final card3 = StatisticCard(
              label: AppSettings.tr('Lượt đăng ký', 'Enrollments'),
              value: '$totalEnrollments',
              icon: Icons.trending_up,
              iconColor: AppColors.successOf(isDark),
              iconBackgroundColor: AppColors.successSoftOf(isDark),
            );
            final card4 = StatisticCard(
              label: AppSettings.tr('Doanh thu', 'Revenue'),
              value: SampleData.formatRevenue(totalRevenue),
              icon: Icons.account_balance_wallet_outlined,
              iconColor: AppColors.warningOf(isDark),
              iconBackgroundColor: AppColors.warningSoftOf(isDark),
              badgeText: 'VNĐ',
              badgeColor: AppColors.successOf(isDark),
            );

            return SingleChildScrollView(
              padding: EdgeInsets.all(isDesktop ? 24 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
            // Banner chào mừng Admin (100% màu đơn tím, không Gradient)
            Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.primaryOf(isDark),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -20,
                    bottom: -24,
                    child: Container(
                      width: 124,
                      height: 124,
                      decoration: BoxDecoration(
                        color: AppColors.primaryDarkOf(isDark),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryDarkOf(isDark),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            AppSettings.tr('QUẢN TRỊ VIÊN', 'ADMINISTRATOR'),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          AppSettings.tr(
                            'Xin chào, $adminName',
                            'Hello, $adminName',
                          ),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppSettings.tr(
                            'Theo dõi khóa học, lượt đăng ký và quản trị nội dung bài giảng.',
                            'Monitor courses, enrollments, and manage lesson content.',
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            // Nút Thêm khóa học (nền trắng chữ tím đậm)
                            SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                onPressed: _openAddCourse,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: const Color(0xFF5B21B6),
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.add, size: 20),
                                label: Text(
                                  AppSettings.tr('Thêm khóa học', 'Add course'),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            // Nút Quản lý khóa học (nền tím đậm chữ trắng)
                            SizedBox(
                              height: 44,
                              child: ElevatedButton(
                                onPressed: _openCourseManagement,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      AppColors.primaryDarkOf(isDark),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  AppSettings.tr(
                                    'Quản lý khóa học',
                                    'Manage courses',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Lưới thống kê: 4 cột ngang trên Chrome, 2x2 trên điện thoại
            if (isDesktop)
              Row(
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 16),
                  Expanded(child: card2),
                  const SizedBox(width: 16),
                  Expanded(child: card3),
                  const SizedBox(width: 16),
                  Expanded(child: card4),
                ],
              )
            else ...[
              Row(
                children: [
                  Expanded(child: card1),
                  const SizedBox(width: 14),
                  Expanded(child: card2),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: card3),
                  const SizedBox(width: 14),
                  Expanded(child: card4),
                ],
              ),
            ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

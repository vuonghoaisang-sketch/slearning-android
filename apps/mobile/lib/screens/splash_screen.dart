import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../widgets/study_s_logo.dart';
import 'login_screen.dart';
import 'main_nav_screen.dart';

// ===============================================================
// MÀN HÌNH KHỞI ĐẦU (SplashScreen)
// Giữ lại để bảo toàn luồng chạy & test hiện có, đổi sang bảng màu Tím Sáng
// và Logo Study-S mới (100% màu đơn, không Gradient)
// ===============================================================
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;

    return Scaffold(
      // Màu nền toàn màn hình
      backgroundColor: AppColors.backgroundOf(isDark),
      body: SafeArea(
        // Dùng SingleChildScrollView + ConstrainedBox để không bao giờ tràn trên màn hình thấp
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const Spacer(),

                      // Logo Study-S vector (không khung nền, đúng phong cách HTML)
                      const StudySLogo(size: 112),
                      const SizedBox(height: 16),

                      // Tên ứng dụng
                      Text(
                        'Slearning',
                        style: TextStyle(
                          // Kích thước và độ đậm chữ
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          // Màu chữ chính
                          color: AppColors.textPrimaryOf(isDark),
                          letterSpacing: -0.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),

                      // Mô tả ngắn
                      Text(
                        AppSettings.tr(
                          'Nền tảng học trực tuyến đơn giản,\nhiện đại và dễ sử dụng trên Android.',
                          'A simple, modern online learning\nplatform for Android.',
                        ),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w400,
                          color: AppColors.textSecondaryOf(isDark),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),

                      // Khối 3 điểm nổi bật (Card màu đơn, viền mảnh 1px)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceOf(isDark),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.borderOf(isDark),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _FeatureItem(
                              icon: Icons.menu_book_rounded,
                              label: AppSettings.tr('Khóa học', 'Courses'),
                              isDark: isDark,
                            ),
                            _FeatureItem(
                              icon: Icons.play_circle_outline,
                              label: AppSettings.tr('Bài học rõ', 'Lessons'),
                              isDark: isDark,
                            ),
                            _FeatureItem(
                              icon: Icons.check_circle_outline,
                              label: AppSettings.tr('Theo dõi', 'Progress'),
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),
                      const SizedBox(height: 24),

                      // Nút chính: Đăng nhập
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const LoginScreen(),
                              ),
                            );
                          },
                          child: Text(
                            AppSettings.tr('Đăng nhập', 'Sign in'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Nút phụ: Bắt đầu học (xem trước dạng khách)
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: OutlinedButton(
                          onPressed: () {
                            SampleData.currentUser = null;
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MainNavScreen(),
                              ),
                            );
                          },
                          child: Text(
                            AppSettings.tr('Bắt đầu học', 'Start learning'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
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

// Ô biểu tượng nhỏ trong thẻ giới thiệu ở SplashScreen
class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _FeatureItem({
    required this.icon,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          // Kích thước khung chứa icon
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.primarySoftOf(isDark),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 22,
            color: AppColors.primaryOf(isDark),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondaryOf(isDark),
          ),
        ),
      ],
    );
  }
}

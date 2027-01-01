import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';

// ===============================================================
// WIDGET DÙNG CHUNG: CARD THỐNG KÊ ADMIN (StatisticCard)
// Dùng trong lưới 2x2 của màn hình Admin Dashboard
// ===============================================================
class StatisticCard extends StatelessWidget {
  // Tiêu đề nhỏ mô tả chỉ số (VD: Tổng số khóa học)
  final String label;

  // Giá trị số lớn hiển thị nổi bật
  final String value;

  // Icon đại diện
  final IconData icon;

  // Màu icon và màu nền khung icon
  final Color iconColor;
  final Color iconBackgroundColor;

  // Chữ phụ ở góc trên phải (VD: "15 bài", "+12%", "VNĐ")
  final String? badgeText;
  final Color? badgeColor;

  // Sự kiện khi chạm vào card (có thể null)
  final VoidCallback? onTap;

  // --- THUỘC TÍNH TÙY CHỈNH ---
  final double borderRadius;
  final EdgeInsets padding;

  const StatisticCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBackgroundColor,
    this.badgeText,
    this.badgeColor,
    this.onTap,
    this.borderRadius = 14,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;

    return Container(
      // Chiều rộng linh hoạt theo cột lưới 2x2
      width: double.infinity,
      decoration: BoxDecoration(
        // Màu nền card
        color: AppColors.surfaceOf(isDark),
        // Độ bo 4 góc
        borderRadius: BorderRadius.circular(borderRadius),
        // Màu và độ dày viền
        border: Border.all(
          color: AppColors.borderOf(isDark),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            // Khoảng cách bên trong card
            padding: padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Hàng trên: Ô icon bên trái + chữ phụ bên phải
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      // Kích thước ô chứa icon
                      width: 48,
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        // Màu nền ô icon
                        color: iconBackgroundColor,
                        // Độ bo góc ô icon
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        size: 26,
                        color: iconColor,
                      ),
                    ),
                    if (badgeText != null) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          badgeText!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: badgeColor ?? AppColors.primaryOf(isDark),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),

                // Giá trị số chính
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryOf(isDark),
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // Nhãn mô tả phía dưới
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondaryOf(isDark),
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

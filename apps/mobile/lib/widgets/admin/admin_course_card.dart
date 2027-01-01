import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../data/sample_data.dart';
import '../../models/course_model.dart';

// ===============================================================
// WIDGET DÙNG CHUNG: CARD KHÓA HỌC TRONG TRANG QUẢN TRỊ ADMIN
// Gồm 3 phần: Thumbnail + Tên/Trạng thái | Thông số | 3 nút (Bài học / Sửa / Xóa)
// ===============================================================
class AdminCourseCard extends StatelessWidget {
  final CourseModel course;
  final int lessonCount;
  final VoidCallback onTapPreview;
  final VoidCallback onTapLessons;
  final VoidCallback onTapEdit;
  final VoidCallback onTapDelete;

  const AdminCourseCard({
    super.key,
    required this.course,
    required this.lessonCount,
    required this.onTapPreview,
    required this.onTapLessons,
    required this.onTapEdit,
    required this.onTapDelete,
  });

  // Trả về cặp màu nền / màu chữ theo trạng thái xuất bản
  (Color, Color) _statusColors(bool isDark) {
    if (course.status == 'Published') {
      return (AppColors.successSoftOf(isDark), AppColors.successOf(isDark));
    }
    if (course.status == 'Archived') {
      return (AppColors.backgroundOf(isDark), AppColors.textMutedOf(isDark));
    }
    return (AppColors.warningSoftOf(isDark), AppColors.warningOf(isDark));
  }

  String _formatCreatedAt(String raw) {
    final cleaned = raw.trim();
    if (cleaned.isEmpty) return '—';
    final dt = DateTime.tryParse(cleaned);
    if (dt == null) return cleaned;
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    return '$d/$m/${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final theme = AppColors.getCoverTheme(course.id);
    final (statusBg, statusTextColor) = _statusColors(isDark);
    final priceColor = course.price <= 0
        ? AppColors.successOf(isDark)
        : AppColors.primaryOf(isDark);
    final priceLabel = course.price <= 0
        ? AppSettings.tr('Miễn phí', 'Free')
        : course.formattedPrice;
    final url = course.thumbnailUrl;

    return Container(
      // Chiều rộng phủ kín màn hình, khoảng cách dưới 14px
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        // Màu nền card
        color: AppColors.surfaceOf(isDark),
        // Góc vuông đồng nhất với ảnh bìa khóa học
        borderRadius: BorderRadius.zero,
        // Màu và độ dày viền
        border: Border.all(
          color: AppColors.borderOf(isDark),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. HÀNG TRÊN: Ảnh bìa chữ nhật + Tên khóa + Badge trạng thái
          InkWell(
            onTap: onTapPreview,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Khung thumbnail hình chữ nhật 16:10 VUÔNG GÓC (không BorderRadius)
                SizedBox(
                  width: 136,
                  child: AspectRatio(
                    aspectRatio: 16 / 10,
                    child: Container(
                      alignment: Alignment.center,
                      color: theme.backgroundColor,
                      child: (url != null && url.isNotEmpty)
                          ? Image.network(
                              url,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  theme.icon,
                                  size: 28,
                                  color: Colors.white,
                                );
                              },
                            )
                          : Icon(theme.icon, size: 28, color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tiêu đề + Badge trạng thái (Wrap tránh overflow trên màn hình hẹp)
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            course.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(isDark),
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              SampleData.getStatusLabel(course.status),
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: statusTextColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Danh mục / chủ đề khóa học (đã bỏ nhãn cấp độ theo yêu cầu)
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoftOf(isDark),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              (course.topic != null && course.topic!.isNotEmpty)
                                  ? course.topic!
                                  : course.category,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryOf(isDark),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (course.description.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          course.description,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondaryOf(isDark),
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.borderOf(isDark)),
          const SizedBox(height: 12),

          // 2. HÀNG THÔNG SỐ: Giá, lượt đăng ký, số bài, ngày tạo
          Wrap(
            spacing: 10,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                priceLabel,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: priceColor,
                ),
              ),
              Text(
                '$lessonCount ${AppSettings.tr('bài học', 'lessons')} • ${_formatCreatedAt(course.createdAt)}',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMutedOf(isDark),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.borderOf(isDark)),
          const SizedBox(height: 12),

          // 3. HÀNG NÚT THAO TÁC: Bài học | Sửa | Xóa
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: onTapLessons,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primarySoftOf(isDark),
                      foregroundColor: AppColors.primaryOf(isDark),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    icon: const Icon(Icons.video_library_outlined, size: 18),
                    label: Text(
                      AppSettings.tr('Bài học', 'Lessons'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 42,
                  child: OutlinedButton.icon(
                    onPressed: onTapEdit,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.backgroundOf(isDark),
                      foregroundColor: AppColors.textPrimaryOf(isDark),
                      side: BorderSide(
                        color: AppColors.borderOf(isDark),
                        width: 1,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(9),
                      ),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(
                      AppSettings.tr('Sửa', 'Edit'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: onTapDelete,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 42,
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.dangerSoftOf(isDark),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    size: 20,
                    color: AppColors.dangerOf(isDark),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

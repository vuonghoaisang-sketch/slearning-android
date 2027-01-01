import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../widgets/study_s_logo.dart';

// ===============================================================
// MÀN HÌNH CÀI ĐẶT (SettingsScreen) — TỐI ƯU RESPONSIVE
// Tăng kích thước icon, tiêu đề, mô tả, chiều cao dòng, Switch,
// nút chọn cỡ chữ và khoảng cách giữa các nhóm trên Chrome & Mobile.
// Giữ nguyên 100% tính năng: Dark Mode, Thông báo, Cỡ chữ, Ngôn ngữ, Giới thiệu.
// ===============================================================
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _openLanguageDialog() async {
    final isDark = AppColors.of(context).isDark;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(AppSettings.tr('Chọn ngôn ngữ', 'Choose language')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                AppSettings.tr(
                  'Ngôn ngữ hiển thị trên toàn ứng dụng.',
                  'Display language across the app.',
                ),
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondaryOf(isDark),
                ),
              ),
              const SizedBox(height: 14),
              _buildLangOption(
                dialogContext: dialogContext,
                code: 'vi',
                title: 'Tiếng Việt',
                subtitle: 'Vietnamese',
                isDark: isDark,
              ),
              const SizedBox(height: 10),
              _buildLangOption(
                dialogContext: dialogContext,
                code: 'en',
                title: 'English',
                subtitle: 'Tiếng Anh',
                isDark: isDark,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppSettings.tr('Đóng', 'Close')),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLangOption({
    required BuildContext dialogContext,
    required String code,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    final isSelected = AppSettings.language == code;
    return InkWell(
      onTap: () {
        Navigator.pop(dialogContext);
        if (AppSettings.language != code) {
          AppSettings.setLanguage(code);
          setState(() {});
          showAppSnackBar(
            context,
            code == 'en'
                ? 'Language switched to English'
                : 'Đã chuyển sang Tiếng Việt',
          );
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primarySoftOf(isDark)
              : AppColors.backgroundOf(isDark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryOf(isDark)
                : AppColors.borderOf(isDark),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(isDark),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMutedOf(isDark),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? AppColors.primaryOf(isDark)
                  : AppColors.textMutedOf(isDark),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openAboutDialog() async {
    final isDark = AppColors.of(context).isDark;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const StudySLogo(size: 68),
              const SizedBox(height: 14),
              Text(
                AppSettings.tr('Giới thiệu Slearning', 'About Slearning'),
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryOf(isDark),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppSettings.tr(
                  'Slearning là ứng dụng học trực tuyến phát triển bằng Flutter cho Android, thiết kế theo phong cách màu đơn sắc Tím sáng hiện đại.',
                  'Slearning is an online learning app built with Flutter for Android, designed with a clean solid Bright Purple interface.',
                ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryOf(isDark),
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(AppSettings.tr('Đóng', 'Close')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final sizes = [
      ('small', AppSettings.tr('Nhỏ', 'Small'), 13.0),
      ('normal', AppSettings.tr('Vừa', 'Normal'), 15.5),
      ('large', AppSettings.tr('Lớn', 'Large'), 18.0),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(AppSettings.tr('Cài đặt', 'Settings')),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final sectionGap = isWide ? 26.0 : 22.0;
            final titleSize = isWide ? 16.5 : 15.0;
            final subtitleSize = isWide ? 14.0 : 13.0;
            final tilePad = EdgeInsets.symmetric(
              horizontal: isWide ? 22 : 16,
              vertical: isWide ? 12 : 8,
            );

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 24 : 18,
                vertical: isWide ? 28 : 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. GIAO DIỆN
                      _buildSectionLabel(
                        AppSettings.tr('GIAO DIỆN', 'APPEARANCE'),
                        isDark,
                        isWide,
                      ),
                      Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          contentPadding: tilePad,
                          value: isDark,
                          onChanged: (value) {
                            AppSettings.setDarkMode(value);
                            setState(() {});
                            showAppSnackBar(
                              context,
                              value
                                  ? AppSettings.tr(
                                      'Đã bật chế độ tối',
                                      'Dark mode enabled',
                                    )
                                  : AppSettings.tr(
                                      'Đã bật chế độ sáng',
                                      'Light mode enabled',
                                    ),
                            );
                          },
                          secondary: _buildIconBox(
                            icon: isDark ? Icons.dark_mode : Icons.light_mode,
                            isDark: isDark,
                            isWide: isWide,
                          ),
                          title: Text(
                            AppSettings.tr(
                              'Chế độ tối (Dark Mode)',
                              'Dark Mode',
                            ),
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(isDark),
                            ),
                          ),
                          subtitle: Text(
                            isDark
                                ? AppSettings.tr(
                                    'Đang dùng nền tối dịu mắt',
                                    'Using dark theme',
                                  )
                                : AppSettings.tr(
                                    'Đang dùng nền sáng rõ nét',
                                    'Using light theme',
                                  ),
                            style: TextStyle(
                              fontSize: subtitleSize,
                              color: AppColors.textSecondaryOf(isDark),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: sectionGap),

                      // 2. THÔNG BÁO
                      _buildSectionLabel(
                        AppSettings.tr('THÔNG BÁO', 'NOTIFICATIONS'),
                        isDark,
                        isWide,
                      ),
                      Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: SwitchListTile(
                          contentPadding: tilePad,
                          value: AppSettings.notificationsEnabled,
                          onChanged: (value) {
                            AppSettings.setNotifications(value);
                            setState(() {});
                            if (value) {
                              showAppSnackBar(
                                context,
                                AppSettings.tr(
                                  'Đã bật thông báo',
                                  'Notifications enabled',
                                ),
                              );
                            }
                          },
                          secondary: _buildIconBox(
                            icon: Icons.notifications_outlined,
                            isDark: isDark,
                            isWide: isWide,
                          ),
                          title: Text(
                            AppSettings.tr(
                              'Nhận thông báo',
                              'Enable notifications',
                            ),
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryOf(isDark),
                            ),
                          ),
                          subtitle: Text(
                            AppSettings.tr(
                              'Hiện thanh thông báo nhỏ khi thao tác',
                              'Show SnackBar alerts on actions',
                            ),
                            style: TextStyle(
                              fontSize: subtitleSize,
                              color: AppColors.textSecondaryOf(isDark),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: sectionGap),

                      // 3. CỠ CHỮ
                      _buildSectionLabel(
                        AppSettings.tr('CỠ CHỮ', 'FONT SIZE'),
                        isDark,
                        isWide,
                      ),
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: EdgeInsets.all(isWide ? 22 : 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  _buildIconBox(
                                    icon: Icons.format_size,
                                    isDark: isDark,
                                    isWide: isWide,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Text(
                                      AppSettings.tr(
                                        'Kích thước chữ',
                                        'Text scale',
                                      ),
                                      style: TextStyle(
                                        fontSize: titleSize,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimaryOf(isDark),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoftOf(isDark),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      AppSettings.fontSizeLabel,
                                      style: TextStyle(
                                        fontSize: isWide ? 13.5 : 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.primaryOf(isDark),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: sizes.map((entry) {
                                  final id = entry.$1;
                                  final label = entry.$2;
                                  final samplePx = entry.$3;
                                  final isSelected = AppSettings.fontSize == id;
                                  return Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5,
                                      ),
                                      child: InkWell(
                                        onTap: () {
                                          AppSettings.setFontSize(id);
                                          setState(() {});
                                          showAppSnackBar(
                                            context,
                                            AppSettings.tr(
                                              'Đã chuyển cỡ chữ sang ${AppSettings.fontSizeLabel}',
                                              'Font size set to ${AppSettings.fontSizeLabel}',
                                            ),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          height: isWide ? 54 : 48,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppColors.primaryOf(isDark)
                                                : AppColors.backgroundOf(
                                                    isDark,
                                                  ),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: isSelected
                                                ? null
                                                : Border.all(
                                                    color: AppColors.borderOf(
                                                      isDark,
                                                    ),
                                                    width: 1,
                                                  ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Text(
                                                'A',
                                                style: TextStyle(
                                                  fontSize: samplePx,
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : AppColors
                                                          .textSecondaryOf(
                                                          isDark,
                                                        ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                label,
                                                style: TextStyle(
                                                  fontSize: isWide ? 14 : 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: isSelected
                                                      ? Colors.white
                                                      : AppColors
                                                          .textSecondaryOf(
                                                          isDark,
                                                        ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: EdgeInsets.all(isWide ? 16 : 14),
                                decoration: BoxDecoration(
                                  color: AppColors.backgroundOf(isDark),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.borderOf(isDark),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  AppSettings.tr(
                                    'Xem trước: Học tập mỗi ngày giúp bạn tiến bộ vững chắc cùng Slearning.',
                                    'Preview: Daily practice helps you grow steadily with Slearning.',
                                  ),
                                  style: TextStyle(
                                    fontSize: isWide ? 14.5 : 13.5,
                                    color: AppColors.textSecondaryOf(isDark),
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: sectionGap),

                      // 4. THÔNG TIN ỨNG DỤNG
                      _buildSectionLabel(
                        AppSettings.tr('THÔNG TIN ỨNG DỤNG', 'APP INFORMATION'),
                        isDark,
                        isWide,
                      ),
                      Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: tilePad,
                              onTap: _openLanguageDialog,
                              leading: _buildIconBox(
                                icon: Icons.language,
                                isDark: isDark,
                                isWide: isWide,
                              ),
                              title: Text(
                                AppSettings.tr('Ngôn ngữ', 'Language'),
                                style: TextStyle(
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimaryOf(isDark),
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    AppSettings.language == 'en'
                                        ? 'English'
                                        : 'Tiếng Việt',
                                    style: TextStyle(
                                      fontSize: isWide ? 14.5 : 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primaryOf(isDark),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chevron_right,
                                    size: isWide ? 24 : 22,
                                    color: AppColors.textMutedOf(isDark),
                                  ),
                                ],
                              ),
                            ),
                            Divider(
                              height: 1,
                              color: AppColors.borderOf(isDark),
                            ),
                            ListTile(
                              contentPadding: tilePad,
                              onTap: _openAboutDialog,
                              leading: _buildIconBox(
                                icon: Icons.info_outline,
                                isDark: isDark,
                                isWide: isWide,
                              ),
                              title: Text(
                                AppSettings.tr(
                                  'Giới thiệu Slearning',
                                  'About Slearning',
                                ),
                                style: TextStyle(
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimaryOf(isDark),
                                ),
                              ),
                              trailing: Icon(
                                Icons.chevron_right,
                                size: isWide ? 24 : 22,
                                color: AppColors.textMutedOf(isDark),
                              ),
                            ),
                            Divider(
                              height: 1,
                              color: AppColors.borderOf(isDark),
                            ),
                            ListTile(
                              contentPadding: tilePad,
                              leading: _buildIconBox(
                                icon: Icons.verified_outlined,
                                isDark: isDark,
                                isWide: isWide,
                              ),
                              title: Text(
                                AppSettings.tr('Phiên bản', 'Version'),
                                style: TextStyle(
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimaryOf(isDark),
                                ),
                              ),
                              trailing: Text(
                                '1.0.0',
                                style: TextStyle(
                                  fontSize: isWide ? 15 : 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textMutedOf(isDark),
                                ),
                              ),
                            ),
                          ],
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

  Widget _buildSectionLabel(String text, bool isDark, bool isWide) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: isWide ? 13 : 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: AppColors.textMutedOf(isDark),
        ),
      ),
    );
  }

  Widget _buildIconBox({
    required IconData icon,
    required bool isDark,
    required bool isWide,
  }) {
    final boxSize = isWide ? 46.0 : 42.0;
    return Container(
      width: boxSize,
      height: boxSize,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySoftOf(isDark),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        icon,
        size: isWide ? 24 : 22,
        color: AppColors.primaryOf(isDark),
      ),
    );
  }
}

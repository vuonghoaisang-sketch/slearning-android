import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../data/sample_data.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/course_service.dart';
import 'change_password_screen.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

// ===============================================================
// MÀN HÌNH TÀI KHOẢN / CÁ NHÂN (ProfileScreen) — TỐI ƯU RESPONSIVE
// - Lấy thông tin tài khoản thật từ Flask API GET /api/auth/me
// - Đồng bộ thống kê thật (số khóa đã đăng ký & tổng bài đã xong) từ GET /api/my-courses
// - Dùng AppColors.of(context) -> tự đổi màu Sáng / Tối NGAY LẬP TỨC
// - Card thông tin 4 dòng: Email → Vai trò → Đổi mật khẩu → Cài đặt ứng dụng
// - Bấm Đổi mật khẩu mở trang mới ChangePasswordScreen
// - Nút Đăng xuất được đẩy xuống thấp cân đối gần đáy màn hình
// ===============================================================
class ProfileScreen extends StatefulWidget {
  final VoidCallback? onDataChanged;

  const ProfileScreen({
    super.key,
    this.onDataChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  int? _enrolledCount;
  int? _completedLessonsCount;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _user = SampleData.currentUser;
    _loadProfile();
  }

  // Gọi GET /api/auth/me và GET /api/my-courses để đồng bộ thông tin và thống kê thật
  Future<void> _loadProfile() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final fetchedUser = await AuthService.instance.getMe();
      int? enrolledCount;
      int? completedCount;

      if (!fetchedUser.isAdmin) {
        final myCourses = await CourseService.instance.getMyCourses();
        enrolledCount = myCourses.length;
        completedCount = myCourses.fold<int>(
          0,
          (sum, course) => sum + course.completedLessons,
        );
      } else {
        enrolledCount = 0;
        completedCount = 0;
      }

      if (!mounted) return;
      setState(() {
        _user = fetchedUser;
        _enrolledCount = enrolledCount;
        _completedLessonsCount = completedCount;
        _errorMessage = null;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        AuthService.instance.logout();
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
        showAppSnackBar(
          context,
          AppSettings.tr(
            'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.',
            'Session expired. Please sign in again.',
          ),
          backgroundColor: AppColors.of(context).danger,
        );
        return;
      }
      setState(() {
        _enrolledCount = null;
        _completedLessonsCount = null;
        _errorMessage = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _enrolledCount = null;
        _completedLessonsCount = null;
        _errorMessage = AppSettings.tr(
          'Không thể tải thông tin tài khoản.',
          'Failed to load profile information.',
        );
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final colors = AppColors.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final dialogColors = AppColors.of(dialogContext);
        return AlertDialog(
          backgroundColor: dialogColors.surface,
          title: Text(
            AppSettings.tr('Đăng xuất tài khoản?', 'Sign out?'),
            style: TextStyle(color: dialogColors.textPrimary),
          ),
          content: Text(
            AppSettings.tr(
              'Bạn sẽ quay về màn hình Đăng nhập và có thể đăng nhập lại bất cứ lúc nào.',
              'You will return to Sign in and can log back in anytime.',
            ),
            style: TextStyle(color: dialogColors.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(AppSettings.tr('Hủy', 'Cancel')),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.danger,
                foregroundColor: Colors.white,
              ),
              child: Text(AppSettings.tr('Đăng xuất', 'Sign out')),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    AuthService.instance.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
    showAppSnackBar(
      context,
      AppSettings.tr('Đã đăng xuất tài khoản', 'Signed out'),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }

  // Mở trang Đổi mật khẩu riêng biệt (ChangePasswordScreen)
  void _openChangePassword(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Lấy bảng màu động từ Theme.of(context) để tự rebuild ngay khi đổi Sáng / Tối
    final colors = AppColors.of(context);
    final user = _user;
    final enrolledText = _enrolledCount != null ? '$_enrolledCount' : '—';
    final completedText =
        _completedLessonsCount != null ? '$_completedLessonsCount' : '—';
    final roleLabel = user == null
        ? AppSettings.tr('Học viên', 'Student')
        : (user.isAdmin
            ? AppSettings.tr('Quản trị viên', 'Administrator')
            : AppSettings.tr('Học viên', 'Student'));

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.surface,
        title: Text(
          AppSettings.tr('Tài khoản', 'Profile'),
          style: TextStyle(color: colors.textPrimary),
        ),
        actions: [
          IconButton(
            tooltip: AppSettings.tr('Cài đặt', 'Settings'),
            onPressed: () => _openSettings(context),
            icon: Icon(
              Icons.settings_outlined,
              size: 24,
              // Dùng colors.textPrimary để nổi rõ trên cả nền sáng và tối
              color: colors.textPrimary,
            ),
          ),
        ],
        bottom: _isLoading
            ? PreferredSize(
                preferredSize: const Size.fromHeight(2),
                child: LinearProgressIndicator(
                  minHeight: 2,
                  color: colors.primary,
                  backgroundColor: colors.primarySoft,
                ),
              )
            : null,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final avatarSize = isWide ? 102.0 : 92.0;
            final avatarTextSize = isWide ? 38.0 : 34.0;
            final nameSize = isWide ? 24.0 : 21.0;
            final emailSize = isWide ? 15.0 : 14.0;
            final sectionGap = isWide ? 16.0 : 14.0;
            final horizontalPadding = isWide ? 24.0 : 16.0;
            final topPadding = isWide ? 18.0 : 14.0;
            // Cách mép dưới màn hình 14px để nút Đăng xuất hiện đủ viền dưới, không phải cuộn
            final bottomPadding = 14.0;
            final minContentHeight =
                (constraints.maxHeight - topPadding - bottomPadding)
                    .clamp(0.0, double.infinity);

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                topPadding,
                horizontalPadding,
                bottomPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  // Giới hạn độ rộng hợp lý trên Chrome và đẩy nút Đăng xuất sát mép dưới
                  // Dùng mainAxisAlignment.spaceBetween (không cần IntrinsicHeight, tránh lỗi overflow)
                  constraints: BoxConstraints(
                    maxWidth: 760,
                    minHeight: minContentHeight,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                        // ===============================
                        // THẺ THÔNG TIN CÁ NHÂN (Avatar lớn + Tên + Email + Vai trò)
                        // ===============================
                        Container(
                          margin: EdgeInsets.zero,
                          padding: EdgeInsets.symmetric(
                            horizontal: isWide ? 28 : 20,
                            vertical: isWide ? 22 : 20,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colors.border,
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              // Avatar tròn
                              Container(
                                width: avatarSize,
                                height: avatarSize,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: colors.primarySoft,
                                  shape: BoxShape.circle,
                                ),
                                child: user != null
                                    ? Text(
                                        user.initial,
                                        style: TextStyle(
                                          fontSize: avatarTextSize,
                                          fontWeight: FontWeight.w800,
                                          color: colors.primary,
                                        ),
                                      )
                                    : Icon(
                                        Icons.person_outline,
                                        size: avatarSize * 0.5,
                                        color: colors.primary,
                                      ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                user?.fullName ??
                                    AppSettings.tr(
                                      'Chưa đăng nhập',
                                      'Not signed in',
                                    ),
                                style: TextStyle(
                                  fontSize: nameSize,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              if (user != null &&
                                  user.username.trim().isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  '@${user.username.trim()}',
                                  style: TextStyle(
                                    fontSize: emailSize - 0.5,
                                    fontWeight: FontWeight.w600,
                                    color: colors.textMuted,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                              const SizedBox(height: 5),
                              Text(
                                user?.email ??
                                    AppSettings.tr(
                                      'Vui lòng đăng nhập tài khoản',
                                      'Please sign in to your account',
                                    ),
                                style: TextStyle(
                                  fontSize: emailSize,
                                  color: colors.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: (user != null && user.isAdmin)
                                      ? colors.warningSoft
                                      : colors.primarySoft,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  roleLabel,
                                  style: TextStyle(
                                    fontSize: isWide ? 14 : 13,
                                    fontWeight: FontWeight.w700,
                                    color: (user != null && user.isAdmin)
                                        ? colors.warning
                                        : colors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: sectionGap),

                        // Thông báo lỗi tải API kèm nút Thử lại (không giả dữ liệu bằng 0)
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: colors.dangerSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: colors.danger,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.cloud_off_outlined,
                                  size: 20,
                                  color: colors.danger,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: colors.danger,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  onPressed: _isLoading ? null : _loadProfile,
                                  style: TextButton.styleFrom(
                                    foregroundColor: colors.danger,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                  ),
                                  child: Text(
                                    AppSettings.tr('Thử lại', 'Retry'),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: sectionGap),
                        ],

                        // ===============================
                        // 2 CARD THỐNG KÊ HỌC TẬP (DỮ LIỆU THẬT TỪ GET /api/my-courses)
                        // ===============================
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatBox(
                                colors: colors,
                                isWide: isWide,
                                value: enrolledText,
                                label: AppSettings.tr(
                                  'Khóa đã đăng ký',
                                  'Enrolled courses',
                                ),
                                icon: Icons.menu_book_rounded,
                                iconColor: colors.primary,
                                bgColor: colors.primarySoft,
                              ),
                            ),
                            SizedBox(width: isWide ? 18 : 14),
                            Expanded(
                              child: _buildStatBox(
                                colors: colors,
                                isWide: isWide,
                                value: completedText,
                                label: AppSettings.tr(
                                  'Bài đã hoàn thành',
                                  'Completed lessons',
                                ),
                                icon: Icons.check_circle,
                                iconColor: colors.success,
                                bgColor: colors.successSoft,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: sectionGap),

                        // ===============================
                        // CARD THÔNG TIN 4 DÒNG: Email → Vai trò → Đổi mật khẩu → Cài đặt
                        // ===============================
                        Container(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            color: colors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: colors.border,
                              width: 1,
                            ),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: Column(
                              children: [
                                _buildInfoTile(
                                  colors: colors,
                                  isWide: isWide,
                                  icon: Icons.mail_outline,
                                  iconColor: colors.textMuted,
                                  label: 'Email',
                                  value: user?.email ?? '—',
                                ),
                                Divider(height: 1, color: colors.border),
                                _buildInfoTile(
                                  colors: colors,
                                  isWide: isWide,
                                  icon: Icons.shield_outlined,
                                  iconColor: colors.textMuted,
                                  label: AppSettings.tr('Vai trò', 'Role'),
                                  value: roleLabel,
                                ),
                                Divider(height: 1, color: colors.border),
                                // Dòng Đổi mật khẩu -> mở ChangePasswordScreen
                                ListTile(
                                  onTap: () => _openChangePassword(context),
                                  visualDensity: VisualDensity.standard,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: isWide ? 22 : 18,
                                    vertical: isWide ? 8 : 6,
                                  ),
                                  leading: Container(
                                    width: isWide ? 44 : 42,
                                    height: isWide ? 44 : 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colors.primarySoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.lock_outline_rounded,
                                      size: isWide ? 24 : 22,
                                      color: colors.primary,
                                    ),
                                  ),
                                  title: Text(
                                    AppSettings.tr(
                                      'Đổi mật khẩu',
                                      'Change password',
                                    ),
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontSize: isWide ? 15.5 : 15,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    AppSettings.tr(
                                      'Cập nhật mật khẩu bảo vệ tài khoản',
                                      'Update your account password',
                                    ),
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontSize: isWide ? 13 : 12.5,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.chevron_right_rounded,
                                    size: isWide ? 24 : 22,
                                    color: colors.textMuted,
                                  ),
                                ),
                                Divider(height: 1, color: colors.border),
                                // Dòng Cài đặt ứng dụng
                                ListTile(
                                  onTap: () => _openSettings(context),
                                  visualDensity: VisualDensity.standard,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: isWide ? 22 : 18,
                                    vertical: isWide ? 8 : 6,
                                  ),
                                  leading: Container(
                                    width: isWide ? 44 : 42,
                                    height: isWide ? 44 : 42,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: colors.primarySoft,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.settings_outlined,
                                      size: isWide ? 24 : 22,
                                      color: colors.primary,
                                    ),
                                  ),
                                  title: Text(
                                    AppSettings.tr(
                                      'Cài đặt ứng dụng',
                                      'App settings',
                                    ),
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontSize: isWide ? 15.5 : 15,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  subtitle: Text(
                                    AppSettings.tr(
                                      'Giao diện Sáng/Tối, thông báo, cỡ chữ, ngôn ngữ',
                                      'Theme, notifications, text size, language',
                                    ),
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontSize: isWide ? 13 : 12.5,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                  trailing: Icon(
                                    Icons.chevron_right_rounded,
                                    size: isWide ? 24 : 22,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Khoảng cách tối thiểu phía trên nút Đăng xuất khi màn hình thấp
                        SizedBox(height: sectionGap),
                        ],
                      ),

                        // ===============================
                        // NÚT ĐĂNG XUẤT VỪA KHỚP Ở DƯỚI CÙNG MÀN HÌNH
                        // ===============================
                        SizedBox(
                          height: isWide ? 54 : 52,
                          child: user != null
                              ? OutlinedButton.icon(
                                  onPressed: () => _confirmLogout(context),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: colors.danger,
                                    side: BorderSide(
                                      color: colors.danger,
                                      width: 1.5,
                                    ),
                                  ),
                                  icon: Icon(
                                    Icons.logout,
                                    size: isWide ? 24 : 22,
                                  ),
                                  label: Text(
                                    AppSettings.tr('Đăng xuất', 'Sign out'),
                                    style: TextStyle(
                                      fontSize: isWide ? 16.5 : 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                )
                              : ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const LoginScreen(),
                                      ),
                                    );
                                  },
                                  child: Text(
                                    AppSettings.tr(
                                      'Đăng nhập tài khoản',
                                      'Sign in',
                                    ),
                                    style: TextStyle(
                                      fontSize: isWide ? 16.5 : 15.5,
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

  Widget _buildInfoTile({
    required AppColorPalette colors,
    required bool isWide,
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return ListTile(
      visualDensity: VisualDensity.standard,
      contentPadding: EdgeInsets.symmetric(
        horizontal: isWide ? 22 : 18,
        vertical: isWide ? 7 : 5,
      ),
      leading: Container(
        width: isWide ? 44 : 42,
        height: isWide ? 44 : 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.background,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: isWide ? 24 : 22, color: iconColor),
      ),
      title: Text(
        label,
        textAlign: TextAlign.left,
        style: TextStyle(
          fontSize: isWide ? 12.5 : 12,
          color: colors.textMuted,
        ),
      ),
      subtitle: Text(
        value,
        textAlign: TextAlign.left,
        style: TextStyle(
          fontSize: isWide ? 15.5 : 15,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
      ),
    );
  }

  Widget _buildStatBox({
    required AppColorPalette colors,
    required bool isWide,
    required String value,
    required String label,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
  }) {
    return Container(
      padding: EdgeInsets.all(isWide ? 18 : 16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.border,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: isWide ? 48 : 46,
            height: isWide ? 48 : 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: isWide ? 26 : 24, color: iconColor),
          ),
          SizedBox(width: isWide ? 14 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isWide ? 26 : 23,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: isWide ? 13.5 : 13,
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

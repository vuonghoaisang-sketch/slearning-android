import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

// ===============================================================
// MÀN HÌNH ĐỔI MẬT KHẨU (ChangePasswordScreen)
// - Thiết kế đồng bộ 100% phong cách Tím Sáng đơn sắc (không Gradient)
// - Dùng AppColors.of(context) để tự đổi màu Sáng / Tối tức thì
// - Hỗ trợ ngôn ngữ VI / EN và Cỡ chữ từ Cài đặt
// - Kết nối API thật PUT /api/auth/change-password
// ===============================================================
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _isLoading = false;

  String? _currentError;
  String? _newError;
  String? _confirmError;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // Kiểm tra dữ liệu 3 ô nhập mật khẩu và gọi PUT /api/auth/change-password
  Future<void> _handleSavePassword() async {
    if (_isLoading) return;

    final currentPass = _currentController.text;
    final newPass = _newController.text;
    final confirmPass = _confirmController.text;

    String? currErr;
    String? newErr;
    String? confErr;

    if (currentPass.trim().isEmpty) {
      currErr = AppSettings.tr(
        'Vui lòng nhập mật khẩu hiện tại',
        'Please enter your current password',
      );
    }

    if (newPass.isEmpty) {
      newErr = AppSettings.tr(
        'Vui lòng nhập mật khẩu mới',
        'Please enter a new password',
      );
    } else if (newPass.length < 8) {
      newErr = AppSettings.tr(
        'Mật khẩu mới phải có ít nhất 8 ký tự',
        'New password must be at least 8 characters',
      );
    }

    if (confirmPass.isEmpty) {
      confErr = AppSettings.tr(
        'Vui lòng nhập lại mật khẩu mới',
        'Please confirm your new password',
      );
    } else if (confirmPass != newPass) {
      confErr = AppSettings.tr(
        'Mật khẩu nhập lại không khớp',
        'Passwords do not match',
      );
    }

    if (currErr != null || newErr != null || confErr != null) {
      setState(() {
        _currentError = currErr;
        _newError = newErr;
        _confirmError = confErr;
      });
      return;
    }

    setState(() => _isLoading = true);

    try {
      await AuthService.instance.changePassword(
        currentPassword: currentPass,
        newPassword: newPass,
      );

      if (!mounted) return;

      // Quay về trang Tài khoản và hiện thanh SnackBar xám cơ bản
      Navigator.pop(context);
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Đổi mật khẩu thành công',
          'Password changed successfully',
        ),
      );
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
      if (e.message.toLowerCase().contains('hiện tại')) {
        setState(() => _currentError = e.message);
      }
      showAppSnackBar(
        context,
        e.message,
        backgroundColor: AppColors.of(context).danger,
      );
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        AppSettings.tr(
          'Không thể đổi mật khẩu. Vui lòng thử lại.',
          'Failed to change password. Please try again.',
        ),
        backgroundColor: AppColors.of(context).danger,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Lấy bảng màu động từ Theme.of(context) -> tự rebuild khi đổi Sáng / Tối
    final colors = AppColors.of(context);

    return Scaffold(
      backgroundColor: colors.background,

      // ===============================
      // HEADER (Nút quay lại + tiêu đề Đổi mật khẩu)
      // ===============================
      appBar: AppBar(
        backgroundColor: colors.surface,
        leading: IconButton(
          tooltip: AppSettings.tr('Quay lại', 'Back'),
          onPressed: () => Navigator.pop(context),
          icon: Icon(
            Icons.arrow_back,
            size: 22,
            color: colors.textPrimary,
          ),
        ),
        title: Text(
          AppSettings.tr('Đổi mật khẩu', 'Change password'),
          style: TextStyle(
            fontSize: 17.5,
            fontWeight: FontWeight.w700,
            color: colors.textPrimary,
          ),
        ),
      ),

      // ===============================
      // BODY (Responsive: căn giữa tối đa 560px trên Chrome, gọn trên mobile)
      // ===============================
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            final cardPadding = isWide ? 28.0 : 20.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 24 : 18,
                vertical: isWide ? 28 : 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // -------------------------------
                      // PHẦN ĐẦU: Hộp icon ổ khóa + tiêu đề + mô tả ngắn
                      // -------------------------------
                      Column(
                        children: [
                          Container(
                            // Kích thước hộp icon ổ khóa
                            width: isWide ? 72 : 64,
                            height: isWide ? 72 : 64,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              // Nền tím nhạt đồng bộ bảng màu
                              color: colors.primarySoft,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.lock_outline_rounded,
                              size: isWide ? 36 : 32,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            AppSettings.tr(
                              'Cập nhật mật khẩu mới',
                              'Set a new password',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isWide ? 23 : 20,
                              fontWeight: FontWeight.w800,
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            AppSettings.tr(
                              'Nhập mật khẩu hiện tại và mật khẩu mới để bảo vệ tài khoản của bạn.',
                              'Enter your current and new password to keep your account secure.',
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: isWide ? 14.5 : 13.5,
                              color: colors.textSecondary,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // -------------------------------
                      // CARD BIỂU MẪU 3 Ô NHẬP MẬT KHẨU
                      // -------------------------------
                      Container(
                        width: double.infinity,
                        margin: EdgeInsets.zero,
                        padding: EdgeInsets.all(cardPadding),
                        decoration: BoxDecoration(
                          // Màu nền card theo chế độ Sáng / Tối
                          color: colors.surface,
                          // Độ bo 4 góc card
                          borderRadius: BorderRadius.circular(14),
                          // Viền mảnh 1px
                          border: Border.all(
                            color: colors.border,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // 1. Mật khẩu hiện tại
                            _buildPasswordLabel(
                              AppSettings.tr(
                                'Mật khẩu hiện tại',
                                'Current password',
                              ),
                              colors,
                            ),
                            TextField(
                              controller: _currentController,
                              obscureText: _hideCurrent,
                              textInputAction: TextInputAction.next,
                              style: TextStyle(
                                fontSize: 14.5,
                                color: colors.textPrimary,
                              ),
                              onChanged: (_) {
                                if (_currentError != null) {
                                  setState(() => _currentError = null);
                                }
                              },
                              decoration: InputDecoration(
                                fillColor: colors.surface,
                                hintText: '••••••••',
                                errorText: _currentError,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                prefixIcon: Icon(
                                  Icons.lock_outline,
                                  size: 20,
                                  color: colors.textMuted,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _hideCurrent
                                      ? AppSettings.tr('Hiện mật khẩu', 'Show')
                                      : AppSettings.tr('Ẩn mật khẩu', 'Hide'),
                                  onPressed: () {
                                    setState(
                                      () => _hideCurrent = !_hideCurrent,
                                    );
                                  },
                                  icon: Icon(
                                    _hideCurrent
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 2. Mật khẩu mới (tối thiểu 8 ký tự)
                            _buildPasswordLabel(
                              AppSettings.tr(
                                'Mật khẩu mới (tối thiểu 8 ký tự)',
                                'New password (min 8 characters)',
                              ),
                              colors,
                            ),
                            TextField(
                              controller: _newController,
                              obscureText: _hideNew,
                              textInputAction: TextInputAction.next,
                              style: TextStyle(
                                fontSize: 14.5,
                                color: colors.textPrimary,
                              ),
                              onChanged: (_) {
                                if (_newError != null) {
                                  setState(() => _newError = null);
                                }
                              },
                              decoration: InputDecoration(
                                fillColor: colors.surface,
                                hintText: '••••••••',
                                errorText: _newError,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                prefixIcon: Icon(
                                  Icons.lock_reset_outlined,
                                  size: 20,
                                  color: colors.textMuted,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _hideNew
                                      ? AppSettings.tr('Hiện mật khẩu', 'Show')
                                      : AppSettings.tr('Ẩn mật khẩu', 'Hide'),
                                  onPressed: () {
                                    setState(() => _hideNew = !_hideNew);
                                  },
                                  icon: Icon(
                                    _hideNew
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // 3. Nhập lại mật khẩu mới
                            _buildPasswordLabel(
                              AppSettings.tr(
                                'Nhập lại mật khẩu mới',
                                'Confirm new password',
                              ),
                              colors,
                            ),
                            TextField(
                              controller: _confirmController,
                              obscureText: _hideConfirm,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _handleSavePassword(),
                              style: TextStyle(
                                fontSize: 14.5,
                                color: colors.textPrimary,
                              ),
                              onChanged: (_) {
                                if (_confirmError != null) {
                                  setState(() => _confirmError = null);
                                }
                              },
                              decoration: InputDecoration(
                                fillColor: colors.surface,
                                hintText: '••••••••',
                                errorText: _confirmError,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                prefixIcon: Icon(
                                  Icons.check_circle_outline,
                                  size: 20,
                                  color: colors.textMuted,
                                ),
                                suffixIcon: IconButton(
                                  tooltip: _hideConfirm
                                      ? AppSettings.tr('Hiện mật khẩu', 'Show')
                                      : AppSettings.tr('Ẩn mật khẩu', 'Hide'),
                                  onPressed: () {
                                    setState(
                                      () => _hideConfirm = !_hideConfirm,
                                    );
                                  },
                                  icon: Icon(
                                    _hideConfirm
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    size: 20,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // -------------------------------
                      // NÚT HÀNH ĐỘNG: Lưu mật khẩu (chính) & Hủy (phụ)
                      // -------------------------------
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _handleSavePassword,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  AppSettings.tr(
                                    'Lưu mật khẩu',
                                    'Save password',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.textSecondary,
                            side: BorderSide(color: colors.border, width: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            AppSettings.tr('Hủy', 'Cancel'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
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

  // Nhãn nằm phía trên từng ô nhập mật khẩu
  Widget _buildPasswordLabel(String text, AppColorPalette colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        textAlign: TextAlign.left,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
          color: colors.textPrimary,
        ),
      ),
    );
  }
}

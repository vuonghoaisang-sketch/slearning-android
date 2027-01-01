import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_styles.dart';
import '../widgets/study_s_logo.dart';

// ===============================================================
// MÀN HÌNH QUÊN MẬT KHẨU 2 BƯỚC (ForgotPasswordScreen)
// Chuyển từ renderForgotPasswordScreen() trong file HTML preview
// LƯU Ý: Chưa kết nối API gửi OTP thật, đang mô phỏng mã mẫu 123456
// ===============================================================
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController =
      TextEditingController(text: 'hocvien@slearning.vn');
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();
  final TextEditingController _confirmPassController = TextEditingController();

  int _step = 1; // Bước 1: nhập email | Bước 2: nhập mã 6 số + mật khẩu mới
  String? _emailError;
  String? _codeError;
  String? _newPassError;
  String? _confirmPassError;

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return email.contains('@') && email.contains('.') && !email.contains(' ');
  }

  // Xử lý Bước 1: gửi mã xác nhận mẫu
  void _handleStep1() {
    final email = _emailController.text.trim();
    String? err;
    if (email.isEmpty) {
      err = AppSettings.tr(
        'Vui lòng nhập email đã đăng ký.',
        'Please enter your registered email.',
      );
    } else if (!_isValidEmail(email)) {
      err = AppSettings.tr(
        'Email không đúng định dạng.',
        'Invalid email format.',
      );
    }

    setState(() => _emailError = err);
    if (err != null) return;

    setState(() {
      _step = 2;
      _codeError = null;
      _newPassError = null;
      _confirmPassError = null;
    });
    showAppSnackBar(
      context,
      AppSettings.tr(
        'Đã gửi mã xác nhận mẫu (123456)',
        'Sample verification code sent (123456)',
      ),
    );
  }

  // Xử lý Bước 2: kiểm tra mã 6 số và mật khẩu mới
  void _handleStep2() {
    final code = _codeController.text.trim();
    final newPass = _newPassController.text;
    final confirmPass = _confirmPassController.text;

    String? codeErr;
    String? newPassErr;
    String? confirmErr;

    if (code.isEmpty) {
      codeErr = AppSettings.tr(
        'Vui lòng nhập mã xác nhận.',
        'Please enter the verification code.',
      );
    } else if (!RegExp(r'^\d{6}$').hasMatch(code)) {
      codeErr = AppSettings.tr(
        'Mã xác nhận phải gồm đúng 6 chữ số.',
        'Verification code must be 6 digits.',
      );
    }

    if (newPass.isEmpty) {
      newPassErr = AppSettings.tr(
        'Vui lòng nhập mật khẩu mới.',
        'Please enter a new password.',
      );
    } else if (newPass.length < 6) {
      newPassErr = AppSettings.tr(
        'Mật khẩu mới phải từ 6 ký tự trở lên.',
        'New password must be at least 6 characters.',
      );
    }

    if (confirmPass.isEmpty) {
      confirmErr = AppSettings.tr(
        'Vui lòng xác nhận mật khẩu mới.',
        'Please confirm your new password.',
      );
    } else if (confirmPass != newPass) {
      confirmErr = AppSettings.tr(
        'Mật khẩu xác nhận không khớp.',
        'Passwords do not match.',
      );
    }

    setState(() {
      _codeError = codeErr;
      _newPassError = newPassErr;
      _confirmPassError = confirmErr;
    });

    if (codeErr != null || newPassErr != null || confirmErr != null) {
      return;
    }

    showAppSnackBar(
      context,
      AppSettings.tr(
        'Cập nhật mật khẩu thành công (mô phỏng)',
        'Password updated successfully (mock)',
      ),
      backgroundColor: AppColors.of(context).success,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;

    return Scaffold(
      // HEADER
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            if (_step == 2) {
              setState(() => _step = 1);
            } else {
              Navigator.pop(context);
            }
          },
          icon: const Icon(Icons.arrow_back),
        ),
        title: Text(AppSettings.tr('Quên mật khẩu', 'Forgot password')),
      ),

      // BODY (Responsive: căn giữa đẹp trên Chrome, gọn trên điện thoại)
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 650;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 20,
                  vertical: isWide ? 28 : 20,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    width: double.infinity,
                    padding: isWide ? const EdgeInsets.all(32) : EdgeInsets.zero,
                    decoration: isWide
                        ? BoxDecoration(
                            color: AppColors.surfaceOf(isDark),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.borderOf(isDark),
                              width: 1,
                            ),
                          )
                        : null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(child: StudySLogo(size: isWide ? 108 : 94)),
              const SizedBox(height: 10),

              // Badge hiển thị Bước 1 / 2 hoặc Bước 2 / 2
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoftOf(isDark),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    AppSettings.tr('Bước $_step / 2', 'Step $_step / 2'),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryOf(isDark),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Text(
                _step == 1
                    ? AppSettings.tr('Khôi phục mật khẩu', 'Reset your password')
                    : AppSettings.tr('Đặt mật khẩu mới', 'Set a new password'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimaryOf(isDark),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _step == 1
                    ? AppSettings.tr(
                        'Nhập email đã đăng ký để nhận mã xác nhận gồm 6 số.',
                        'Enter your registered email to receive a 6-digit code.',
                      )
                    : AppSettings.tr(
                        'Nhập mã đã gửi tới ${_emailController.text.trim()} và mật khẩu mới.',
                        'Enter the code sent to ${_emailController.text.trim()} and your new password.',
                      ),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondaryOf(isDark),
                ),
              ),
              const SizedBox(height: 22),

              if (_step == 1) ...[
                Text(
                  'Email',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryOf(isDark),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) {
                    if (_emailError != null) setState(() => _emailError = null);
                  },
                  decoration: InputDecoration(
                    hintText: 'hocvien@slearning.vn',
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      size: 20,
                      color: AppColors.textMutedOf(isDark),
                    ),
                    errorText: _emailError,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: AppStyles.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _handleStep1,
                    child: Text(
                      AppSettings.tr(
                        'Gửi mã xác nhận',
                        'Send verification code',
                      ),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                Text(
                  AppSettings.tr(
                    'Mã xác nhận (6 số)',
                    'Verification code (6 digits)',
                  ),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryOf(isDark),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  onChanged: (_) {
                    if (_codeError != null) setState(() => _codeError = null);
                  },
                  style: const TextStyle(letterSpacing: 3),
                  decoration: InputDecoration(
                    hintText: '123456',
                    counterText: '',
                    errorText: _codeError,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  AppSettings.tr('Mật khẩu mới', 'New password'),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryOf(isDark),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _newPassController,
                  obscureText: true,
                  onChanged: (_) {
                    if (_newPassError != null) {
                      setState(() => _newPassError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: AppSettings.tr(
                      'Tối thiểu 6 ký tự',
                      'At least 6 characters',
                    ),
                    errorText: _newPassError,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  AppSettings.tr(
                    'Xác nhận mật khẩu mới',
                    'Confirm new password',
                  ),
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryOf(isDark),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _confirmPassController,
                  obscureText: true,
                  onChanged: (_) {
                    if (_confirmPassError != null) {
                      setState(() => _confirmPassError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: AppSettings.tr(
                      'Nhập lại mật khẩu mới',
                      'Re-enter new password',
                    ),
                    errorText: _confirmPassError,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: AppStyles.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _handleStep2,
                    child: Text(
                      AppSettings.tr('Cập nhật mật khẩu', 'Update password'),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 14),
              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    AppSettings.tr('Quay lại Đăng nhập', 'Back to Sign in'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryOf(isDark),
                    ),
                  ),
                ),
              ),
                      ],
                    ),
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

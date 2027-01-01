// ===============================================================
// MODEL NGƯỜI DÙNG (tương thích JSON từ Flask REST API)
// ===============================================================
class UserModel {
  // Mã người dùng
  final int id;

  // Tên đăng nhập duy nhất từ Backend
  final String username;

  // Họ tên đầy đủ
  final String fullName;

  // Địa chỉ email
  final String email;

  // Vai trò: 'USER' hoặc 'ADMIN'
  final String role;

  UserModel({
    required this.id,
    this.username = '',
    required this.fullName,
    required this.email,
    required this.role,
  });

  // Chuyển JSON từ Flask API thành đối tượng UserModel
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawUsername = (json['username'] ?? '').toString().trim();
    final rawFullName = (json['full_name'] ?? '').toString().trim();

    return UserModel(
      id: int.tryParse((json['id'] ?? 0).toString()) ?? 0,
      username: rawUsername,
      // Nếu backend chưa trả full_name thì fallback sang username để luôn có tên hiển thị
      fullName: rawFullName.isNotEmpty ? rawFullName : rawUsername,
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'USER').toString().toUpperCase(),
    );
  }

  // Chuyển đối tượng thành JSON khi gửi lên API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'email': email,
      'role': role,
    };
  }

  // Kiểm tra tài khoản có phải Quản trị viên hay không
  bool get isAdmin => role == 'ADMIN';

  // Nhãn hiển thị vai trò tiếng Việt
  String get roleLabel => isAdmin ? 'Quản trị viên' : 'Học viên';

  // Lấy chữ cái đầu tên để hiển thị trong Avatar tròn
  String get initial {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) {
      return 'U';
    }
    final parts = trimmed.split(RegExp(r'\s+'));
    return parts.last[0].toUpperCase();
  }
}

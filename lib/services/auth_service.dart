import 'dart:typed_data';
import 'notification_service.dart';

/// Auth sementara (tanpa server). Semua data hanya tersimpan di memori,
/// jadi akun baru hilang saat aplikasi di-restart penuh.
class AppUser {
  String fullName;
  String nickname;
  String phone;
  String email;
  String password;
  String memberId;

  // Foto profil (disimpan sebagai bytes supaya jalan di semua platform)
  Uint8List? photoBytes;

  // Pengaturan notifikasi pengingat tenggat (default sesuai desain)
  bool remindH3;
  bool remindH1;
  bool remindDayH;

  // Verifikasi dua langkah
  bool twoStepEnabled;

  AppUser({
    required this.fullName,
    required this.nickname,
    required this.phone,
    required this.email,
    required this.password,
    required this.memberId,
    this.photoBytes,
    this.remindH3 = false,
    this.remindH1 = false,
    this.remindDayH = true,
    this.twoStepEnabled = false,
  });
}

class AuthService {
  // Akun dummy bawaan
  static final List<AppUser> _users = [
    AppUser(
      fullName: 'Pustakawan',
      nickname: 'angang',
      phone: '08123456789',
      email: 'angang@gmail.com',
      password: '12345678',
      memberId: 'LIB-2026-087',
    ),
  ];

  /// User yang sedang login (null jika belum login)
  static AppUser? currentUser;

  /// Kode verifikasi dua langkah (demo, tanpa SMS/email sungguhan)
  static const String demoOtp = '123456';

  static AppUser? _find(String id) {
    final key = id.trim().toLowerCase();
    if (key.isEmpty) return null;
    for (final u in _users) {
      if (u.email.toLowerCase() == key || u.phone == key) return u;
    }
    return null;
  }

  /// Cek email/telepon + kata sandi TANPA langsung login
  static AppUser? checkCredentials(String id, String pw) {
    final user = _find(id);
    if (user != null && user.password == pw) return user;
    return null;
  }

  static void signIn(AppUser user) => currentUser = user;

  /// Login langsung (tanpa verifikasi dua langkah)
  static bool login(String id, String pw) {
    final user = checkCredentials(id, pw);
    if (user == null) return false;
    signIn(user);
    return true;
  }

  static bool verifyOtp(String code) => code.trim() == demoOtp;

  static void logout() => currentUser = null;

  /// Mengembalikan pesan error, atau null jika berhasil
  static String? register({
    required String fullName,
    required String nickname,
    required String phone,
    required String email,
    required String password,
    required String confirm,
  }) {
    fullName = fullName.trim();
    nickname = nickname.trim();
    phone = phone.trim();
    email = email.trim().toLowerCase();

    if ([fullName, nickname, phone, email, password, confirm].any((e) => e.isEmpty)) {
      return 'Semua kolom harus diisi';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return 'Format email tidak valid';
    }
    if (!RegExp(r'^[0-9]{9,15}$').hasMatch(phone)) {
      return 'Nomor telepon harus 9-15 digit angka';
    }
    if (password.length < 8) return 'Kata sandi minimal 8 karakter';
    if (password != confirm) return 'Konfirmasi kata sandi tidak sama';
    if (_find(email) != null) return 'Email sudah terdaftar';
    if (_find(phone) != null) return 'Nomor telepon sudah terdaftar';

    _users.add(AppUser(
      fullName: fullName,
      nickname: nickname,
      phone: phone,
      email: email,
      password: password,
      memberId: 'LIB-2026-${(87 + _users.length).toString().padLeft(3, '0')}',
    ));

    NotificationService.instance.add(
      email,
      category: 'Berhasil',
      title: 'Akun berhasil dibuat',
      message: 'Selamat datang di Pustakahara, $nickname!',
    );
    return null;
  }

  /// Jika sudah login -> akun yang login. Jika belum (dari "Lupa kata sandi?")
  /// -> akun dicari dari email/telepon yang diketik di halaman Login.
  static String? changePassword(String current, String newPw, String confirm,
      {String? identifier}) {
    final user = currentUser ?? _find(identifier ?? '');
    if (user == null) {
      return 'Isi Email/Nomor Telepon di halaman Login terlebih dahulu';
    }
    if (current.isEmpty || newPw.isEmpty || confirm.isEmpty) {
      return 'Semua kolom harus diisi';
    }
    if (current != user.password) return 'Kata sandi lama salah';
    if (newPw.length < 8) return 'Kata sandi baru minimal 8 karakter';
    if (newPw != confirm) return 'Konfirmasi kata sandi tidak sama';
    user.password = newPw;

    NotificationService.instance.add(
      user.email,
      category: 'Berhasil',
      title: 'Kata sandi diubah',
      message: 'Kata sandi akunmu berhasil diperbarui.',
    );
    return null;
  }
}

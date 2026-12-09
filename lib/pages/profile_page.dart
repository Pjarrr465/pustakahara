import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/auth_service.dart';
import '../theme/app_colors.dart';
import '../widgets/app_logo.dart';
import '../widgets/logout_dialog.dart';
import '../widgets/profile_dialogs.dart';
import '../widgets/snack.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _picker = ImagePicker();

  AppUser? get _user => AuthService.currentUser;

  Future<void> _pick(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (file == null) return; // dibatalkan
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _user?.photoBytes = bytes);
      showMessage(context, 'Foto profil diperbarui');
    } catch (_) {
      if (!mounted) return;
      showMessage(context, 'Tidak bisa mengambil foto. Periksa izin kamera/galeri.');
    }
  }

  void _showPhotoSheet() {
    final hasPhoto = _user?.photoBytes != null;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Foto Profil',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              ListTile(
                leading: const Icon(Icons.photo_camera_rounded, color: AppColors.green),
                title: const Text('Ambil Foto', style: TextStyle(fontSize: 13)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pick(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppColors.green),
                title: const Text('Pilih dari Galeri', style: TextStyle(fontSize: 13)),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pick(ImageSource.gallery);
                },
              ),
              if (hasPhoto)
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: Color(0xFFDC2F55)),
                  title: const Text('Hapus Foto',
                      style: TextStyle(fontSize: 13, color: Color(0xFFDC2F55))),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() => _user?.photoBytes = null);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photo = _user?.photoBytes;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                _header(photo),
                // kartu menumpuk di tepi bawah header
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: -50,
                  child: SizedBox(height: 132, child: _MemberCard(photo: photo)),
                ),
              ],
            ),
            const SizedBox(height: 62), // 50 (kartu keluar header) + jarak
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const _MenuItem(
                    icon: Icons.history_rounded,
                    color: AppColors.green,
                    tile: Color(0xFFE3F6EC),
                    title: 'Riwayat Peminjaman',
                    subtitle: 'Arsip Buku yang Pernah Dipinjam & Di kembalikan',
                  ),
                  _MenuItem(
                    icon: Icons.notifications_none_rounded,
                    color: AppColors.green,
                    tile: const Color(0xFFE3F6EC),
                    title: 'Pengaturan Notifikasi',
                    subtitle: 'Pengingat Tenggat Jatuh Tempo (WhatsApp, Email)',
                    onTap: () => showNotificationSettingsDialog(context),
                  ),
                  _MenuItem(
                    icon: Icons.verified_user_outlined,
                    color: const Color(0xFF4F46E5),
                    tile: const Color(0xFFE8E9FB),
                    title: 'Keamanan Akun',
                    subtitle: 'Kata Sandi & Verifikasi Login',
                    onTap: () => showSecurityDialog(context),
                  ),
                  _MenuItem(
                    icon: Icons.help_outline_rounded,
                    color: const Color(0xFFD97706),
                    tile: const Color(0xFFFEF3DC),
                    title: 'Bantuan & FAQ',
                    subtitle: 'Ketentuan, Denda, & Kontak Pustakawan',
                    onTap: () => showServiceDialog(context),
                  ),
                  _MenuItem(
                    icon: Icons.logout_rounded,
                    color: const Color(0xFFDC2F55),
                    tile: const Color(0xFFFCE4EA),
                    title: 'Log Out',
                    subtitle: 'Keluar dari sesi akun saat ini',
                    onTap: () => showLogoutDialog(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _header(Uint8List? photo) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 110),
      decoration: const BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(48)),
      ),
      child: Column(
        children: [
          Text(
            _user?.fullName ?? 'Pustakawan',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            _user?.email ?? '-',
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: _showPhotoSheet,
            child: SizedBox(
              width: 108,
              height: 108,
              child: Stack(
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.green,
                          shape: BoxShape.circle,
                        ),
                        child: CircleAvatar(
                          radius: 44,
                          backgroundColor: AppColors.field,
                          backgroundImage: photo == null ? null : MemoryImage(photo),
                          child: photo == null
                              ? const Icon(Icons.person_rounded,
                                  size: 50, color: AppColors.green)
                              : null,
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    bottom: 4,
                    child: CircleAvatar(
                      radius: 15,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.edit_rounded, size: 14, color: AppColors.green),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final Uint8List? photo;
  const _MemberCard({this.photo});

  static const _bars = [1, 2, 1, 3, 1, 1, 2, 1, 3, 1, 2, 1, 1, 3, 1, 2, 1, 2, 1, 1, 3, 1, 2, 1];

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B1F2E), Color(0xFF1F3B3A)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              AppLogo(size: 18),
              SizedBox(width: 6),
              Text(
                'Pustakawan Card',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0x33FFFFFF),
                  borderRadius: BorderRadius.circular(8),
                  image: photo == null
                      ? null
                      : DecorationImage(image: MemoryImage(photo!), fit: BoxFit.cover),
                ),
                child: photo == null
                    ? const Icon(Icons.person_rounded, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user?.nickname ?? '-',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    user?.memberId ?? '-',
                    style: const TextStyle(
                        color: Colors.white, fontSize: 9, letterSpacing: 1),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Akses Pustakawan Tanpa Batas',
                    style: TextStyle(color: Color(0xFF4ADE80), fontSize: 8),
                  ),
                ],
              ),
            ],
          ),
          const Spacer(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Terverifikasi Aktif',
                style: TextStyle(color: Colors.white, fontSize: 8),
              ),
              Row(
                children: [
                  for (final w in _bars)
                    Container(
                      width: w.toDouble(),
                      height: 14,
                      margin: const EdgeInsets.only(right: 1.5),
                      color: Colors.white,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color tile;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _MenuItem({
    required this.icon,
    required this.color,
    required this.tile,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: tile,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 9, color: AppColors.hint),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

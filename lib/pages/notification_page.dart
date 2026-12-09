import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/library_service.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';

/// Pusat Notifikasi. Semua isinya berasal dari data asli:
/// - Berhasil      : peminjaman, pengembalian, ganti kata sandi, dst.
/// - Tenggat Waktu : pinjaman aktif + status pengingat (sesuai Pengaturan Notifikasi)
/// - Info Buku     : buku yang disimpan / dihapus dari simpanan
class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  static const _tabs = ['Berhasil', 'Tenggat Waktu', 'Info Buku'];
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _header(context),
          Expanded(
            child: ListenableBuilder(
              listenable: Listenable.merge([
                LibraryService.instance,
                NotificationService.instance,
              ]),
              builder: (context, _) =>
                  _tab == 1 ? _dueList() : _eventList(_tabs[_tab]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 48, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              ),
              const Text(
                'Pusat Notifikasi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_tabs.length, (i) {
              final selected = i == _tab;
              return GestureDetector(
                onTap: () => setState(() => _tab = i),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : AppColors.green,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white),
                  ),
                  child: Text(
                    _tabs[i],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: selected ? AppColors.green : Colors.white,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ---- Tab Berhasil & Info Buku -------------------------------------------
  Widget _eventList(String category) {
    final items = NotificationService.instance.of(LibraryService.userKey, category);
    if (items.isEmpty) return _empty('Belum ada notifikasi');

    final icon = category == 'Berhasil'
        ? Icons.check_circle_rounded
        : Icons.bookmark_rounded;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final n in items)
          _Tile(
            icon: icon,
            title: n.title,
            message: n.message,
            footnote: formatWaktu(n.time),
          ),
      ],
    );
  }

  // ---- Tab Tenggat Waktu ----------------------------------------------------
  Widget _dueList() {
    final lib = LibraryService.instance;
    final user = AuthService.currentUser;
    final loans = lib.loansByDueDate;

    final active = [
      if (user?.remindH3 == true) 'H-3',
      if (user?.remindH1 == true) 'H-1',
      if (user?.remindDayH == true) 'Hari H',
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.green),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengingat aktif: ${active.isEmpty ? 'tidak ada' : active.join(', ')}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              const Text(
                'Ubah di Profil > Pengaturan Notifikasi',
                style: TextStyle(fontSize: 9, color: AppColors.hint),
              ),
            ],
          ),
        ),
        if (loans.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: _empty('Belum ada buku yang dipinjam'),
          )
        else
          for (final loan in loans)
            _Tile(
              icon: Icons.alarm_rounded,
              title: loan.book.title,
              message: 'Jatuh tempo ${formatTanggal(loan.dueDate)}',
              chip: lib.statusText(loan),
              level: lib.statusLevel(loan),
            ),
      ],
    );
  }

  Widget _empty(String text) {
    return Center(
      child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.hint)),
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? footnote;
  final String? chip;
  final LoanStatus level;

  const _Tile({
    required this.icon,
    required this.title,
    required this.message,
    this.footnote,
    this.chip,
    this.level = LoanStatus.normal,
  });

  @override
  Widget build(BuildContext context) {
    final Color chipBg;
    final Color chipFg;
    switch (level) {
      case LoanStatus.late:
        chipBg = const Color(0xFFFCE4EA);
        chipFg = const Color(0xFFDC2F55);
      case LoanStatus.soon:
        chipBg = const Color(0xFFFEF3DC);
        chipFg = const Color(0xFFD97706);
      case LoanStatus.normal:
        chipBg = AppColors.field;
        chipFg = AppColors.green;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.field,
            child: Icon(icon, size: 16, color: AppColors.green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                Text(
                  message,
                  style: const TextStyle(fontSize: 10, color: AppColors.hint),
                ),
                if (footnote != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      footnote!,
                      style: const TextStyle(fontSize: 9, color: AppColors.hint),
                    ),
                  ),
              ],
            ),
          ),
          if (chip != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: chipBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                chip!,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: chipFg,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

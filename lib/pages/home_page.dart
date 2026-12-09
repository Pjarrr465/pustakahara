import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/library_service.dart';
import '../theme/app_colors.dart';
import '../widgets/book_card.dart';
import '../widgets/book_detail_dialog.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _populer = false; // false = Rekomendasi, true = Paling Populer

  @override
  Widget build(BuildContext context) {
    final books = _populer ? populer : rekomendasi;

    return Scaffold(
      body: Column(
        children: [
          _header(context),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _chip(
                'Rekomendasi',
                !_populer,
                () => setState(() => _populer = false),
              ),
              const SizedBox(width: 6),
              _chip(
                'Paling Populer',
                _populer,
                () => setState(() => _populer = true),
              ),
            ],
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: books.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (_, i) => BookCard(
                book: books[i],
                onTap: () => showBookDetail(context, books[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
      decoration: const BoxDecoration(
        color: AppColors.green,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Selamat Datang\nPustakawan,',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: LibraryService.instance,
                builder: (context, _) => IconButton(
                  onPressed: () => Navigator.pushNamed(context, '/notif'),
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_rounded,
                        color: Colors.white,
                      ),
                      // titik merah jika ada pengingat tenggat yang aktif
                      if (LibraryService.instance.activeReminders.isNotEmpty)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: const Color(0xFFDC2F55),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.5),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListenableBuilder(
              listenable: LibraryService.instance,
              builder: (context, _) {
                final lib = LibraryService.instance;
                final count = lib.loans.length;
                final next = lib.nextLoan;
                return IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          Icons.menu_book_rounded,
                          'Buku Dipinjam',
                          count == 0 ? '-' : '$count buku',
                        ),
                      ),
                      const VerticalDivider(width: 16),
                      Expanded(
                        child: _Stat(
                          Icons.access_time_rounded,
                          'Tanggal Tenggat',
                          next == null ? '-' : formatTanggal(next.dueDate),
                          alert: next != null && next.remainingDays < 0,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.field : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool alert;
  const _Stat(this.icon, this.label, this.value, {this.alert = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: AppColors.field,
          child: Icon(icon, size: 14, color: AppColors.green),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 9, color: AppColors.hint),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: alert ? const Color(0xFFDC2F55) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

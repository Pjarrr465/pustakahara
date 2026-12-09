import 'package:flutter/foundation.dart';
import '../models/book.dart';
import 'auth_service.dart';
import 'notification_service.dart';

const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Contoh: 24 Nov 2026
String formatTanggal(DateTime d) => '${d.day} ${_bulan[d.month - 1]} ${d.year}';

/// Contoh: 24 Nov 2026, 09:05
String formatWaktu(DateTime d) {
  final jam = d.hour.toString().padLeft(2, '0');
  final menit = d.minute.toString().padLeft(2, '0');
  return '${formatTanggal(d)}, $jam:$menit';
}

class Loan {
  final Book book;
  final int days;
  final DateTime borrowedAt;

  const Loan({required this.book, required this.days, required this.borrowedAt});

  DateTime get dueDate => borrowedAt.add(Duration(days: days));

  /// Sisa hari sampai jatuh tempo (negatif jika terlambat)
  int get remainingDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.difference(today).inDays;
  }
}

enum LoanStatus { normal, soon, late }

/// Pinjaman & buku tersimpan, dipisah per akun. Data hanya di memori.
/// Beranda, halaman Buku, dan Pusat Notifikasi semuanya membaca dari sini,
/// jadi angka dan tanggalnya selalu sama.
class LibraryService extends ChangeNotifier {
  LibraryService._();
  static final LibraryService instance = LibraryService._();

  static const int maxSlots = 3;
  static const List<int> durations = [7, 14, 21];

  final Map<String, List<Loan>> _loans = {};
  final Map<String, List<Book>> _saved = {};

  /// Kunci akun yang sedang aktif (sama dengan yang dipakai NotificationService)
  static String get userKey => AuthService.currentUser?.email ?? '_guest';

  List<Loan> get loans => List.unmodifiable(_loans[userKey] ?? const <Loan>[]);
  List<Book> get saved => List.unmodifiable(_saved[userKey] ?? const <Book>[]);

  bool get slotFull => loans.length >= maxSlots;
  bool isBorrowed(Book book) => loans.any((l) => l.book.id == book.id);
  bool isSaved(Book book) => saved.any((b) => b.id == book.id);

  /// Pinjaman diurutkan dari tenggat terdekat
  List<Loan> get loansByDueDate {
    final list = [...loans];
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  /// Pinjaman dengan tenggat terdekat (null jika tidak ada)
  Loan? get nextLoan {
    final list = loansByDueDate;
    return list.isEmpty ? null : list.first;
  }

  /// Label pengingat yang jatuh HARI INI sesuai Pengaturan Notifikasi
  String? reminderLabel(Loan loan) {
    final u = AuthService.currentUser;
    if (u == null) return null;
    final r = loan.remainingDays;
    if (r == 0 && u.remindDayH) return 'Hari H jatuh tempo';
    if (r == 1 && u.remindH1) return 'H-1 jatuh tempo';
    if (r == 3 && u.remindH3) return 'H-3 jatuh tempo';
    return null;
  }

  /// Pinjaman yang sedang memicu pengingat (termasuk yang terlambat)
  List<Loan> get activeReminders =>
      loans.where((l) => l.remainingDays < 0 || reminderLabel(l) != null).toList();

  LoanStatus statusLevel(Loan loan) {
    if (loan.remainingDays < 0) return LoanStatus.late;
    if (reminderLabel(loan) != null || loan.remainingDays == 0) {
      return LoanStatus.soon;
    }
    return LoanStatus.normal;
  }

  String statusText(Loan loan) {
    final r = loan.remainingDays;
    if (r < 0) return 'Terlambat ${-r} hari';
    final reminder = reminderLabel(loan);
    if (reminder != null) return reminder;
    if (r == 0) return 'Jatuh tempo hari ini';
    return 'Sisa $r hari';
  }

  /// Dipanggil saat pengaturan berubah supaya tampilan ikut diperbarui
  void refresh() => notifyListeners();

  /// Mengembalikan pesan error, atau null jika berhasil
  String? borrow(Book book, int days) {
    if (isBorrowed(book)) return 'Buku ini sedang kamu pinjam';
    if (slotFull) {
      return 'Slot pinjam penuh (maks. $maxSlots buku). '
          'Simpan buku ini dengan ikon bookmark.';
    }
    final loan = Loan(book: book, days: days, borrowedAt: DateTime.now());
    _loans.putIfAbsent(userKey, () => <Loan>[]).add(loan);
    _saved[userKey]?.removeWhere((b) => b.id == book.id);

    NotificationService.instance.add(
      userKey,
      category: 'Berhasil',
      title: 'Peminjaman berhasil',
      message:
          'Buku "${book.title}" berhasil dipinjam. Jatuh tempo ${formatTanggal(loan.dueDate)}.',
    );
    notifyListeners();
    return null;
  }

  void returnBook(Loan loan) {
    _loans[userKey]?.removeWhere((l) => l.book.id == loan.book.id);
    NotificationService.instance.add(
      userKey,
      category: 'Berhasil',
      title: 'Buku dikembalikan',
      message: 'Buku "${loan.book.title}" sudah dikembalikan. Slot pinjam kosong lagi.',
    );
    notifyListeners();
  }

  /// Mengembalikan true jika sekarang tersimpan, false jika dihapus
  bool toggleSaved(Book book) {
    final list = _saved.putIfAbsent(userKey, () => <Book>[]);
    final index = list.indexWhere((b) => b.id == book.id);
    final nowSaved = index == -1;
    if (nowSaved) {
      list.add(book);
    } else {
      list.removeAt(index);
    }
    NotificationService.instance.add(
      userKey,
      category: 'Info Buku',
      title: nowSaved ? 'Buku disimpan' : 'Dihapus dari tersimpan',
      message: nowSaved
          ? '"${book.title}" ditambahkan ke Buku Tersimpan.'
          : '"${book.title}" dihapus dari Buku Tersimpan.',
    );
    notifyListeners();
    return nowSaved;
  }
}

import 'package:flutter/foundation.dart';

class AppNotification {
  final String category; // 'Berhasil' atau 'Info Buku'
  final String title;
  final String message;
  final DateTime time;

  const AppNotification({
    required this.category,
    required this.title,
    required this.message,
    required this.time,
  });
}

/// Riwayat notifikasi per akun (kunci = email). Hanya di memori.
class NotificationService extends ChangeNotifier {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final Map<String, List<AppNotification>> _items = {};

  void add(
    String userKey, {
    required String category,
    required String title,
    required String message,
  }) {
    _items.putIfAbsent(userKey, () => <AppNotification>[]).insert(
          0, // terbaru di paling atas
          AppNotification(
            category: category,
            title: title,
            message: message,
            time: DateTime.now(),
          ),
        );
    notifyListeners();
  }

  List<AppNotification> of(String userKey, String category) {
    final all = _items[userKey] ?? const <AppNotification>[];
    return all.where((n) => n.category == category).toList();
  }
}

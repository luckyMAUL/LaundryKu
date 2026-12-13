import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/notification_item.dart';
import '../../../../domain/repositories/laundry_repository.dart';

class NotificationsViewModel extends ChangeNotifier {
  NotificationsViewModel(this._repository);

  final LaundryRepository _repository;

  List<NotificationItem> _items = const [];
  bool isLoading = false;
  String? errorMessage;

  List<NotificationItem> get items => _items;

  Map<String, List<NotificationItem>> get grouped {
    final map = <String, List<NotificationItem>>{};
    for (final item in _items) {
      map.putIfAbsent(item.groupLabel, () => []).add(item);
    }
    return map;
  }

  int get unreadCount => _items.where((item) => !item.isRead).length;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _items = await _repository.getNotifications();
    } catch (_) {
      errorMessage = 'Gagal memuat notifikasi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAllRead() async {
    if (unreadCount == 0) return;
    _items = _items.map((item) => item.copyWith(isRead: true)).toList();
    notifyListeners();
    await _repository.markAllNotificationsRead();
  }

  void markRead(String id) {
    _items = _items
        .map((item) => item.id == id ? item.copyWith(isRead: true) : item)
        .toList();
    notifyListeners();
  }
}

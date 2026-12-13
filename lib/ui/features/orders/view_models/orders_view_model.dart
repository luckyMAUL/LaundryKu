import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/order.dart';
import '../../../../domain/models/order_status.dart';
import '../../../../domain/repositories/laundry_repository.dart';

enum OrdersTab { active, history }

class OrdersViewModel extends ChangeNotifier {
  OrdersViewModel(this._repository);

  final LaundryRepository _repository;

  List<Order> _orders = const [];
  bool isLoading = false;
  String? errorMessage;
  OrdersTab _tab = OrdersTab.active;

  OrdersTab get tab => _tab;

  List<Order> get orders => _orders;

  List<Order> get activeOrders =>
      _orders.where((order) => !isHistory(order)).toList(growable: false);

  List<Order> get historyOrders =>
      _orders.where(isHistory).toList(growable: false);

  List<Order> get visibleOrders =>
      _tab == OrdersTab.active ? activeOrders : historyOrders;

  int get activeCount => activeOrders.length;
  int get historyCount => historyOrders.length;

  bool isHistory(Order order) => order.status == OrderStatus.received;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      _orders = await _repository.getOrders();
    } catch (_) {
      errorMessage = 'Gagal memuat pesanan. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectTab(OrdersTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    notifyListeners();
  }
}

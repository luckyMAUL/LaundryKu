import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/order.dart';
import '../../../../domain/repositories/laundry_repository.dart';

abstract class BaseOrderViewModel extends ChangeNotifier {
  BaseOrderViewModel(this._repository);

  final LaundryRepository _repository;

  Order? order;
  bool isLoading = false;
  bool isBusy = false;
  String? errorMessage;

  Future<void> load(String orderId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      order = await _repository.getOrder(orderId);
    } catch (error) {
      errorMessage = 'Pesanan tidak ditemukan.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> runBusy(Future<void> Function() action) async {
    isBusy = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
    } catch (error) {
      errorMessage = 'Terjadi kesalahan. Silakan coba lagi.';
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }
}

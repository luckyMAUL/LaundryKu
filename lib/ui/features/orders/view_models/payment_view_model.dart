import '../../../../domain/models/payment_method.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import 'base_order_view_model.dart';

class PaymentViewModel extends BaseOrderViewModel {
  PaymentViewModel(super.repository) : _repository = repository;

  final LaundryRepository _repository;

  PaymentMethod _selectedMethod = PaymentMethod.qris;

  PaymentMethod get selectedMethod => _selectedMethod;

  int get serviceCost => order == null
      ? 0
      : (order!.service.pricePerKg * order!.weightKg).round();

  int get pickupFee => order == null ? 0 : order!.finalPrice - serviceCost;

  int get total => order?.finalPrice ?? 0;

  void selectMethod(PaymentMethod method) {
    if (_selectedMethod == method) return;
    _selectedMethod = method;
    notifyListeners();
  }

  Future<bool> pay(String orderId) async {
    var success = false;
    await runBusy(() async {
      order = await _repository.payOrder(orderId, _selectedMethod);
      success = true;
    });
    return success;
  }
}

import 'base_order_view_model.dart';

class BillDetailViewModel extends BaseOrderViewModel {
  BillDetailViewModel(super.repository);

  int get serviceCost => order == null
      ? 0
      : (order!.service.pricePerKg * order!.weightKg).round();

  int get pickupFee => order == null ? 0 : order!.finalPrice - serviceCost;

  int get total => order?.finalPrice ?? 0;
}

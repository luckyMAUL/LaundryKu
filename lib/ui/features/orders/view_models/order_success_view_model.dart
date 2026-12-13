import '../../../../domain/models/order.dart';
import 'base_order_view_model.dart';

class OrderSuccessViewModel extends BaseOrderViewModel {
  OrderSuccessViewModel(super.repository, {Order? initialOrder}) {
    if (initialOrder != null) {
      order = initialOrder;
    } else {
      load('LK-88291');
    }
  }
}

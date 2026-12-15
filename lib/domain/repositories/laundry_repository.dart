import '../models/customer.dart';
import '../models/laundry_service.dart';
import '../models/notification_item.dart';
import '../models/order.dart';
import '../models/payment_method.dart';

abstract interface class LaundryRepository {
  Future<Customer> getCustomer();
  Future<List<LaundryService>> getServices();
  Future<List<LaundryItemType>> getItemTypes();

  Future<Order> submitOrder(OrderDraft draft);
  Future<List<Order>> getOrders();
  Future<Order> getOrder(String orderId);

  /// Stream daftar pesanan pengguna (real-time pada Firestore,
  /// emit sekali pada Mock).
  Stream<List<Order>> watchOrders();

  Future<Order> payOrder(String orderId, PaymentMethod method);
  Future<Order> confirmOrderReceived(String orderId);

  Future<List<NotificationItem>> getNotifications();
  Future<void> markAllNotificationsRead();

  /// Stream notifikasi pengguna (real-time pada Firestore,
  /// emit sekali pada Mock).
  Stream<List<NotificationItem>> watchNotifications();

  Future<Customer> updateAddress(Address address);
}

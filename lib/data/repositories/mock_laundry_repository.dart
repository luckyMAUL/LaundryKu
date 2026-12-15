import '../../domain/models/customer.dart';
import '../../domain/models/laundry_service.dart';
import '../../domain/models/notification_item.dart';
import '../../domain/models/order.dart';
import '../../domain/models/payment_method.dart';
import '../../domain/repositories/laundry_repository.dart';
import '../services/mock_laundry_api_service.dart';

class MockLaundryRepository implements LaundryRepository {
  MockLaundryRepository({MockLaundryApiService? apiService})
    : _apiService = apiService ?? MockLaundryApiService();

  final MockLaundryApiService _apiService;

  Customer? _customer;

  @override
  Future<Customer> getCustomer() async {
    return _customer ??= await _apiService.fetchCustomer();
  }

  @override
  Future<List<LaundryService>> getServices() => _apiService.fetchServices();

  @override
  Future<List<LaundryItemType>> getItemTypes() =>
      _apiService.fetchItemTypes();

  @override
  Future<Order> submitOrder(OrderDraft draft) => _apiService.createOrder(draft);

  @override
  Future<List<Order>> getOrders() => _apiService.fetchOrders();

  @override
  Future<Order> getOrder(String orderId) => _apiService.fetchOrder(orderId);

  @override
  Stream<List<Order>> watchOrders() => Stream.fromFuture(getOrders());

  @override
  Future<Order> payOrder(String orderId, PaymentMethod method) =>
      _apiService.payOrder(orderId, method);

  @override
  Future<Order> confirmOrderReceived(String orderId) =>
      _apiService.confirmOrderReceived(orderId);

  @override
  Future<List<NotificationItem>> getNotifications() =>
      _apiService.fetchNotifications();

  @override
  Future<void> markAllNotificationsRead() =>
      _apiService.markAllNotificationsRead();

  @override
  Stream<List<NotificationItem>> watchNotifications() =>
      Stream.fromFuture(getNotifications());

  @override
  Future<Customer> updateAddress(Address address) async {
    final customer = await _apiService.updateAddress(address);
    _customer = customer;
    return customer;
  }
}

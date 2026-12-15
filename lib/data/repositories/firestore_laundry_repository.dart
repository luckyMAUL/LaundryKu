import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../domain/models/customer.dart';
import '../../domain/models/laundry_service.dart';
import '../../domain/models/notification_item.dart';
import '../../domain/models/order.dart';
import '../../domain/models/payment_method.dart';
import '../../domain/repositories/laundry_repository.dart';
import 'firestore_notification_repository.dart';
import 'firestore_order_repository.dart';

/// Implementasi [LaundryRepository] berbasis Cloud Firestore (Spark plan).
///
/// Profil pelanggan dibaca dari `users/{uid}`; jika dokumen belum ada,
/// dipakai profil contoh default agar Beranda/Profil tetap bisa dibuka.
/// Pesanan & notifikasi didelegasikan ke [FirestoreOrderRepository] dan
/// [FirestoreNotificationRepository] (real-time via `snapshots()`).
/// Katalog layanan & jenis cucian masih konstanta aplikasi, sama dengan
/// data mock.
class FirestoreLaundryRepository implements LaundryRepository {
  factory FirestoreLaundryRepository(
    FirebaseFirestore firestore,
    String userId, {
    FirestoreOrderRepository? orderRepository,
    FirestoreNotificationRepository? notificationRepository,
  }) {
    return FirestoreLaundryRepository._(
      firestore,
      userId,
      orderRepository ??
          FirestoreOrderRepository(firestore, userId),
      notificationRepository ??
          FirestoreNotificationRepository(firestore, userId),
    );
  }

  FirestoreLaundryRepository._(
    this._firestore,
    this._userId,
    this._orders,
    this._notifications,
  );

  static const _defaultCustomer = Customer(
    id: 'CUST-001',
    name: 'Budi',
    points: 1450,
    email: 'budi.santoso@gmail.com',
    phone: '+62 812-3456-7890',
    address: Address(
      id: 'ADDR-001',
      label: 'Alamat Penjemputan',
      detail: 'Jl. Mayor Kusen No. 42, Mertoyudan, Kab. Magelang (Pagar Putih)',
    ),
  );

  static const _services = <LaundryService>[
    LaundryService(
      id: 'cuci-kering',
      name: 'Cuci Kering',
      description: 'Pencucian wangi & kering teratur',
      pricePerKg: 6000,
    ),
    LaundryService(
      id: 'cuci-setrika',
      name: 'Cuci Setrika',
      description: 'Bersih, licin, lipatan rapi siap lemari',
      pricePerKg: 8000,
      isPopular: true,
    ),
    LaundryService(
      id: 'setrika-saja',
      name: 'Setrika Saja',
      description: 'Uap presisi dengan pewangi pakaian',
      pricePerKg: 5000,
    ),
  ];

  static const _itemTypes = <LaundryItemType>[
    LaundryItemType(id: 'pakaian', label: 'Pakaian'),
    LaundryItemType(id: 'selimut', label: 'Selimut'),
    LaundryItemType(id: 'sepatu', label: 'Sepatu'),
    LaundryItemType(id: 'lainnya', label: 'Lainnya'),
  ];

  final FirebaseFirestore _firestore;
  final String _userId;
  final FirestoreOrderRepository _orders;
  final FirestoreNotificationRepository _notifications;

  Customer? _customerCache;

  DocumentReference<Map<String, dynamic>> get _userDoc =>
      _firestore.collection('users').doc(_userId);

  @override
  Future<Customer> getCustomer() async {
    final cached = _customerCache;
    if (cached != null) return cached;

    final doc = await _userDoc.get();
    if (!doc.exists) {
      _customerCache = _defaultCustomer;
      return _defaultCustomer;
    }
    _customerCache = customerFromDoc(doc);
    return _customerCache!;
  }

  @override
  Future<List<LaundryService>> getServices() async => _services;

  @override
  Future<List<LaundryItemType>> getItemTypes() async => _itemTypes;

  @override
  Future<Order> submitOrder(OrderDraft draft) => _orders.createOrder(draft);

  @override
  Future<List<Order>> getOrders() => _orders.getOrders();

  @override
  Future<Order> getOrder(String orderId) => _orders.getOrder(orderId);

  @override
  Stream<List<Order>> watchOrders() => _orders.watchOrders();

  @override
  Future<Order> payOrder(String orderId, PaymentMethod method) =>
      _orders.payOrder(orderId, method);

  @override
  Future<Order> confirmOrderReceived(String orderId) =>
      _orders.confirmOrderReceived(orderId);

  @override
  Future<List<NotificationItem>> getNotifications() =>
      _notifications.getNotifications();

  @override
  Future<void> markAllNotificationsRead() =>
      _notifications.markAllNotificationsRead();

  @override
  Stream<List<NotificationItem>> watchNotifications() =>
      _notifications.watchNotifications();

  @override
  Future<Customer> updateAddress(Address address) async {
    await _userDoc.set({
      'address': {
        'id': address.id,
        'label': address.label,
        'detail': address.detail,
      },
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    final current = _customerCache ?? _defaultCustomer;
    _customerCache = current.copyWith(address: address);
    return _customerCache!;
  }

  /// Memetakan dokumen `users/{uid}` ke model [Customer] dengan fallback
  /// ke nilai default bila field belum terisi.
  static Customer customerFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final fallback = _defaultCustomer;
    final addressMap = data['address'];
    final address = addressMap is Map<String, dynamic>
        ? Address(
            id: _asString(addressMap['id'], fallback.address.id),
            label: _asString(addressMap['label'], fallback.address.label),
            detail: _asString(addressMap['detail'], fallback.address.detail),
          )
        : fallback.address;
    final points = data['points'];

    return Customer(
      id: doc.id,
      name: _asString(data['name'], fallback.name),
      points: points is num ? points.toInt() : fallback.points,
      address: address,
      email: _asString(data['email'], fallback.email),
      phone: _asString(data['phone'], fallback.phone),
    );
  }

  static String _asString(Object? value, String fallback) {
    return value is String && value.isNotEmpty ? value : fallback;
  }
}

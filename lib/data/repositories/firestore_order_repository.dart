import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../domain/models/customer.dart';
import '../../domain/models/laundry_service.dart';
import '../../domain/models/order.dart';
import '../../domain/models/order_status.dart';
import '../../domain/models/payment_method.dart';

/// Repository pesanan berbasis Cloud Firestore.
///
/// Satu dokumen per pesanan pada koleksi `orders/{orderId}` dengan field
/// `userId` sebagai pemilik. Daftar dibaca real-time lewat [watchOrders];
/// pengurutan dilakukan di sisi klien berdasarkan `createdAt` agar tidak
/// membutuhkan composite index (Spark plan).
class FirestoreOrderRepository {
  FirestoreOrderRepository(this._firestore, this._userId);

  static const pickupFee = 5000;
  static const weighedKg = 4.5;

  final FirebaseFirestore _firestore;
  final String _userId;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection('orders');

  Query<Map<String, dynamic>> get _userOrders =>
      _orders.where('userId', isEqualTo: _userId);

  /// Daftar pesanan sekali baca dikembalikan sekuens baru dulu.
  Future<List<Order>> getOrders() async {
    final snapshot = await _userOrders.get();
    final orders = snapshot.docs.map(orderFromDoc).toList();
    return _sortedDesc(orders, snapshot);
  }

  /// Stream pesanan real-time, urutan sama dengan [getOrders].
  Stream<List<Order>> watchOrders() {
    return _userOrders.snapshots().map((snapshot) {
      final orders = snapshot.docs.map(orderFromDoc).toList();
      return _sortedDesc(orders, snapshot);
    });
  }

  Future<Order> getOrder(String orderId) async {
    final doc = await _orders.doc(orderId).get();
    if (!doc.exists) {
      throw StateError('Pesanan $orderId tidak ditemukan');
    }
    return orderFromDoc(doc);
  }

  /// Membuat pesanan baru, meniru aturan mock: estimasi dari berat awal,
  /// tagihan akhir dari berat timbangan mitra (4,5 kg) + ongkir.
  Future<Order> createOrder(OrderDraft draft) async {
    final id = 'LK-${DateTime.now().millisecondsSinceEpoch}';
    final estimatedPrice = (draft.service.pricePerKg * draft.weightKg).round();
    final finalPrice =
        (draft.service.pricePerKg * weighedKg).round() + pickupFee;
    final order = Order(
      id: id,
      orderNumber: '#$id',
      service: draft.service,
      itemTypes: draft.itemTypes,
      weightKg: weighedKg,
      estimatedPrice: estimatedPrice,
      finalPrice: finalPrice,
      pickupAddress: draft.pickupAddress,
      pickupSchedule: draft.pickupSchedule,
      status: OrderStatus.awaitingPickup,
      note: draft.note,
    );
    await _orders.doc(id).set({
      ...orderToMap(order, _userId),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return order;
  }

  Future<Order> payOrder(String orderId, PaymentMethod method) async {
    await _orders.doc(orderId).update({
      'status': (method == PaymentMethod.cash
              ? OrderStatus.cashPending
              : OrderStatus.paid)
          .name,
      'paymentMethod': method.name,
      'paidAtLabel': 'Hari ini, 15.15 WIB',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return getOrder(orderId);
  }

  Future<Order> confirmOrderReceived(String orderId) async {
    await _orders.doc(orderId).update({
      'status': OrderStatus.received.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return getOrder(orderId);
  }

  List<Order> _sortedDesc(
    List<Order> orders,
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final createdAtById = <String, DateTime>{};
    for (final doc in snapshot.docs) {
      final value = doc.data()['createdAt'];
      if (value is Timestamp) createdAtById[doc.id] = value.toDate();
    }
    final sorted = [...orders]
      ..sort(
        (a, b) => (createdAtById[b.id] ?? DateTime.fromMillisecondsSinceEpoch(0))
            .compareTo(
              createdAtById[a.id] ?? DateTime.fromMillisecondsSinceEpoch(0),
            ),
      );
    return List.unmodifiable(sorted);
  }

  /// Memetakan model [Order] ke dokumen Firestore (tanpa timestamp).
  static Map<String, dynamic> orderToMap(Order order, String userId) {
    return {
      'userId': userId,
      'orderNumber': order.orderNumber,
      'service': {
        'id': order.service.id,
        'name': order.service.name,
        'description': order.service.description,
        'pricePerKg': order.service.pricePerKg,
        'isPopular': order.service.isPopular,
      },
      'itemTypes': [
        for (final item in order.itemTypes)
          {'id': item.id, 'label': item.label},
      ],
      'weightKg': order.weightKg,
      'estimatedPrice': order.estimatedPrice,
      'finalPrice': order.finalPrice,
      'pickupAddress': {
        'id': order.pickupAddress.id,
        'label': order.pickupAddress.label,
        'detail': order.pickupAddress.detail,
      },
      'pickupSchedule': order.pickupSchedule,
      'status': order.status.name,
      if (order.note != null) 'note': order.note,
      'partnerName': order.partnerName,
      'courierName': order.courierName,
      'courierVehicle': order.courierVehicle,
      'estimatedReadyLabel': order.estimatedReadyLabel,
      if (order.paymentMethod != null)
        'paymentMethod': order.paymentMethod!.name,
      if (order.paidAtLabel != null) 'paidAtLabel': order.paidAtLabel,
      'proofPhotoCount': order.proofPhotoCount,
      'isBillAvailable': order.isBillAvailable,
      'progress': [
        for (final step in order.progress)
          {
            'title': step.title,
            'description': step.description,
            if (step.timeLabel != null) 'timeLabel': step.timeLabel,
            'isCompleted': step.isCompleted,
            'isActive': step.isActive,
          },
      ],
    };
  }

  /// Memetakan dokumen Firestore kembali ke model [Order].
  static Order orderFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final serviceMap = _asMap(data['service']);
    final addressMap = _asMap(data['pickupAddress']);
    final rawItems = data['itemTypes'];
    final rawProgress = data['progress'];

    return Order(
      id: doc.id,
      orderNumber: _asString(data['orderNumber'], '#${doc.id}'),
      service: LaundryService(
        id: _asString(serviceMap['id'], ''),
        name: _asString(serviceMap['name'], 'Layanan'),
        description: _asString(serviceMap['description'], ''),
        pricePerKg: _asInt(serviceMap['pricePerKg']),
        isPopular: serviceMap['isPopular'] == true,
      ),
      itemTypes: rawItems is List
          ? [
              for (final raw in rawItems)
                if (raw is Map<String, dynamic>)
                  LaundryItemType(
                    id: _asString(raw['id'], ''),
                    label: _asString(raw['label'], ''),
                  ),
            ]
          : const [],
      weightKg: _asDouble(data['weightKg']),
      estimatedPrice: _asInt(data['estimatedPrice']),
      finalPrice: _asInt(data['finalPrice']),
      pickupAddress: Address(
        id: _asString(addressMap['id'], ''),
        label: _asString(addressMap['label'], 'Alamat Penjemputan'),
        detail: _asString(addressMap['detail'], ''),
      ),
      pickupSchedule: _asString(data['pickupSchedule'], ''),
      status: _statusFromName(data['status'] as String?),
      note: data['note'] as String?,
      partnerName: _asString(
        data['partnerName'],
        'LaundryKu Express Kemang',
      ),
      courierName: _asString(data['courierName'], 'Budi Santoso'),
      courierVehicle: _asString(data['courierVehicle'], 'Honda Vario'),
      estimatedReadyLabel: _asString(
        data['estimatedReadyLabel'],
        'Besok, 12.00 WIB',
      ),
      paymentMethod: _paymentMethodFromName(data['paymentMethod'] as String?),
      paidAtLabel: data['paidAtLabel'] as String?,
      proofPhotoCount: _asInt(data['proofPhotoCount'], fallback: 3),
      progress: rawProgress is List
          ? [
              for (final raw in rawProgress)
                if (raw is Map<String, dynamic>)
                  OrderProgressStep(
                    title: _asString(raw['title'], ''),
                    description: _asString(raw['description'], ''),
                    timeLabel: raw['timeLabel'] as String?,
                    isCompleted: raw['isCompleted'] == true,
                    isActive: raw['isActive'] == true,
                  ),
            ]
          : const [],
      isBillAvailable: data['isBillAvailable'] != false,
    );
  }

  static OrderStatus _statusFromName(String? name) {
    for (final status in OrderStatus.values) {
      if (status.name == name) return status;
    }
    return OrderStatus.awaitingPickup;
  }

  static PaymentMethod? _paymentMethodFromName(String? name) {
    for (final method in PaymentMethod.values) {
      if (method.name == name) return method;
    }
    return null;
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    return const {};
  }

  static String _asString(Object? value, String fallback) {
    return value is String ? value : fallback;
  }

  static int _asInt(Object? value, {int fallback = 0}) {
    return value is num ? value.toInt() : fallback;
  }

  static double _asDouble(Object? value) {
    return value is num ? value.toDouble() : 0;
  }
}

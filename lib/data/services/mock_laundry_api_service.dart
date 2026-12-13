import '../../domain/models/customer.dart';
import '../../domain/models/laundry_service.dart';
import '../../domain/models/notification_item.dart';
import '../../domain/models/order.dart';
import '../../domain/models/order_status.dart';
import '../../domain/models/payment_method.dart';

class MockLaundryApiService {
  static const _delay = Duration(milliseconds: 450);

  Customer _customer = const Customer(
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

  static const _pickupAddress = Address(
    id: 'ADDR-001',
    label: 'Alamat Penjemputan',
    detail: 'Jl. Mayor Kusen No. 42, Mertoyudan, Kab. Magelang (Pagar Putih)',
  );

  static const _cuciSetrika = LaundryService(
    id: 'cuci-setrika',
    name: 'Cuci Setrika',
    description: 'Bersih, licin, lipatan rapi siap lemari',
    pricePerKg: 8000,
    isPopular: true,
  );

  static const _cuciKering = LaundryService(
    id: 'cuci-kering',
    name: 'Cuci Kering',
    description: 'Pencucian wangi & kering teratur',
    pricePerKg: 6000,
  );

  static const _setrikaSaja = LaundryService(
    id: 'setrika-saja',
    name: 'Setrika Saja',
    description: 'Uap presisi dengan pewangi pakaian',
    pricePerKg: 5000,
  );

  static const _demoOrder = Order(
    id: 'LK-88291',
    orderNumber: '#LK-88291',
    service: _cuciSetrika,
    itemTypes: [
      LaundryItemType(id: 'pakaian', label: 'Pakaian'),
      LaundryItemType(id: 'selimut', label: 'Selimut'),
    ],
    weightKg: 4.5,
    estimatedPrice: 24000,
    finalPrice: 41000,
    pickupAddress: _pickupAddress,
    pickupSchedule: 'Hari ini, 14.00 - 16.00 WIB',
    status: OrderStatus.awaitingPayment,
    note: 'Pagar putih, titip di pos depan.',
  );

  static const _awaitingPickupOrder = Order(
    id: 'LK-88410',
    orderNumber: '#LK-88410',
    service: _cuciKering,
    itemTypes: [LaundryItemType(id: 'pakaian', label: 'Pakaian')],
    weightKg: 3.0,
    estimatedPrice: 18000,
    finalPrice: 18000,
    pickupAddress: _pickupAddress,
    pickupSchedule: 'Hari ini, 15.00 - 17.00 WIB',
    status: OrderStatus.awaitingPickup,
  );

  static const _readyOrder = Order(
    id: 'LK-88304',
    orderNumber: '#LK-88304',
    service: _setrikaSaja,
    itemTypes: [LaundryItemType(id: 'pakaian', label: 'Pakaian')],
    weightKg: 2.0,
    estimatedPrice: 10000,
    finalPrice: 15000,
    pickupAddress: _pickupAddress,
    pickupSchedule: 'Kemarin, 13.00 - 15.00 WIB',
    status: OrderStatus.ready,
    paymentMethod: PaymentMethod.qris,
    paidAtLabel: 'Kemarin, 15.30 WIB',
  );

  static const _receivedOrderA = Order(
    id: 'LK-87902',
    orderNumber: '#LK-87902',
    service: _cuciSetrika,
    itemTypes: [
      LaundryItemType(id: 'pakaian', label: 'Pakaian'),
      LaundryItemType(id: 'sepatu', label: 'Sepatu'),
    ],
    weightKg: 3.5,
    estimatedPrice: 28000,
    finalPrice: 33000,
    pickupAddress: _pickupAddress,
    pickupSchedule: 'Senin, 09.00 - 11.00 WIB',
    status: OrderStatus.received,
    paymentMethod: PaymentMethod.eWallet,
    paidAtLabel: 'Senin, 11.20 WIB',
  );

  static const _receivedOrderB = Order(
    id: 'LK-87715',
    orderNumber: '#LK-87715',
    service: _cuciKering,
    itemTypes: [LaundryItemType(id: 'selimut', label: 'Selimut')],
    weightKg: 2.5,
    estimatedPrice: 15000,
    finalPrice: 20000,
    pickupAddress: _pickupAddress,
    pickupSchedule: 'Minggu lalu, 10.00 - 12.00 WIB',
    status: OrderStatus.received,
    paymentMethod: PaymentMethod.virtualAccount,
    paidAtLabel: 'Minggu lalu, 12.05 WIB',
  );

  final Map<String, Order> _orders = {
    _demoOrder.id: _demoOrder,
    _awaitingPickupOrder.id: _awaitingPickupOrder,
    _readyOrder.id: _readyOrder,
    _receivedOrderA.id: _receivedOrderA,
    _receivedOrderB.id: _receivedOrderB,
  };

  final List<NotificationItem> _notifications = [
    const NotificationItem(
      id: 'NOTIF-001',
      title: 'Cucian sedang diantar',
      message: 'Mitra sedang mengantar cucian ke alamatmu. Siapkan penerima ya!',
      timeLabel: 'Baru saja',
      groupLabel: 'HARI INI',
      kind: NotificationKind.delivering,
      orderId: 'LK-88291',
      actionLabel: 'Lacak',
      metaLabel: 'Kurir: Budi Santoso (Honda Vario)',
    ),
    const NotificationItem(
      id: 'NOTIF-002',
      title: 'Cucian selesai',
      message:
          'Cucianmu sudah selesai diproses dengan wangi Sakura Fresh. Rapi & higienis.',
      timeLabel: '17.30 WIB',
      groupLabel: 'HARI INI',
      kind: NotificationKind.finished,
      orderId: 'LK-88304',
      metaLabel: 'Setrika Uap Ekstra • Order #LK-88304',
    ),
    const NotificationItem(
      id: 'NOTIF-003',
      title: 'Berat dan tagihan siap, silakan bayar',
      message: 'Berat 4,5 kg • Total Rp 41.000',
      timeLabel: '15.10 WIB',
      groupLabel: 'HARI INI',
      kind: NotificationKind.billReady,
      orderId: 'LK-88291',
      actionLabel: 'Bayar Sekarang',
      metaLabel: 'Metode: QRIS / E-Wallet',
    ),
    const NotificationItem(
      id: 'NOTIF-004',
      title: 'Pesanan berhasil dibuat',
      message:
          'Pesanan #LK-88291 telah diteruskan ke mitra LaundryKu. Driver menuju lokasi jemput.',
      timeLabel: 'Kemarin, 14.00',
      groupLabel: 'KEMARIN',
      kind: NotificationKind.orderCreated,
      orderId: 'LK-88291',
      metaLabel: 'Jl. Anggrek No. 12, Kebayoran Baru',
    ),
  ];

  Future<Customer> fetchCustomer() async {
    await Future<void>.delayed(_delay);
    return _customer;
  }

  Future<List<LaundryService>> fetchServices() async {
    await Future<void>.delayed(_delay);
    return _services;
  }

  Future<List<LaundryItemType>> fetchItemTypes() async {
    await Future<void>.delayed(_delay);
    return _itemTypes;
  }

  Future<Order> createOrder(OrderDraft draft) async {
    await Future<void>.delayed(_delay);
    const id = 'LK-88291';
    const pickupFee = 5000;
    const weighedKg = 4.5;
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
    _orders[id] = order;
    return order;
  }

  Future<List<Order>> fetchOrders() async {
    await Future<void>.delayed(_delay);
    return _orders.values.toList(growable: false);
  }

  Future<Order> fetchOrder(String orderId) async {
    await Future<void>.delayed(_delay);
    final order = _orders[orderId];
    if (order == null) {
      throw StateError('Pesanan $orderId tidak ditemukan');
    }
    return order;
  }

  Future<Order> payOrder(String orderId, PaymentMethod method) async {
    await Future<void>.delayed(_delay);
    final order = await fetchOrder(orderId);
    final updated = order.copyWith(
      status: method == PaymentMethod.cash
          ? OrderStatus.cashPending
          : OrderStatus.paid,
      paymentMethod: method,
      paidAtLabel: 'Hari ini, 15.15 WIB',
    );
    _orders[orderId] = updated;
    return updated;
  }

  Future<Order> confirmOrderReceived(String orderId) async {
    await Future<void>.delayed(_delay);
    final order = await fetchOrder(orderId);
    final updated = order.copyWith(status: OrderStatus.received);
    _orders[orderId] = updated;
    return updated;
  }

  Future<List<NotificationItem>> fetchNotifications() async {
    await Future<void>.delayed(_delay);
    return List<NotificationItem>.unmodifiable(_notifications);
  }

  Future<void> markAllNotificationsRead() async {
    await Future<void>.delayed(_delay);
    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
  }

  Future<Customer> updateAddress(Address address) async {
    await Future<void>.delayed(_delay);
    _customer = _customer.copyWith(address: address);
    return _customer;
  }
}

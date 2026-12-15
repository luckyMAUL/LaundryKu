import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:laundryku/data/repositories/firestore_laundry_repository.dart';
import 'package:laundryku/data/repositories/firestore_notification_repository.dart';
import 'package:laundryku/data/repositories/firestore_order_repository.dart';
import 'package:laundryku/domain/models/customer.dart';
import 'package:laundryku/domain/models/laundry_service.dart';
import 'package:laundryku/domain/models/notification_item.dart';
import 'package:laundryku/domain/models/order.dart';
import 'package:laundryku/domain/models/order_status.dart';
import 'package:laundryku/domain/models/payment_method.dart';

const _service = LaundryService(
  id: 'cuci-setrika',
  name: 'Cuci Setrika',
  description: 'Bersih, licin, lipatan rapi siap lemari',
  pricePerKg: 8000,
  isPopular: true,
);

const _address = Address(
  id: 'ADDR-001',
  label: 'Alamat Penjemputan',
  detail: 'Jl. Mayor Kusen No. 42, Mertoyudan, Kab. Magelang (Pagar Putih)',
);

OrderDraft _draft() => const OrderDraft(
  service: _service,
  itemTypes: [LaundryItemType(id: 'pakaian', label: 'Pakaian')],
  weightKg: 3.0,
  pickupAddress: _address,
  pickupSchedule: 'Hari ini, 14.00 - 16.00 WIB',
  note: 'Pagar putih.',
);

void main() {
  group('FirestoreOrderRepository', () {
    test('createOrder menulis dokumen dan getOrder membaca kembali', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreOrderRepository(firestore, 'user-1');

      final created = await repository.createOrder(_draft());

      expect(created.id, startsWith('LK-'));
      expect(created.estimatedPrice, 24000);
      expect(created.finalPrice, 41000);
      expect(created.status, OrderStatus.awaitingPickup);

      final doc = await firestore.collection('orders').doc(created.id).get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['userId'], 'user-1');
      expect(doc.data()!['status'], 'awaitingPickup');
      expect(doc.data()!['weightKg'], 4.5);

      final fetched = await repository.getOrder(created.id);
      expect(fetched.orderNumber, created.orderNumber);
      expect(fetched.serviceAndItemsLabel, created.serviceAndItemsLabel);
      expect(fetched.pickupAddress.detail, _address.detail);
    });

    test('watchOrders meng-emit pesanan secara real-time', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreOrderRepository(firestore, 'user-1');

      final created = await repository.createOrder(_draft());
      final watched = await repository.watchOrders().first;

      expect(watched, hasLength(1));
      expect(watched.single.id, created.id);
    });

    test('payOrder & confirmOrderReceived memperbarui status', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreOrderRepository(firestore, 'user-1');

      final created = await repository.createOrder(_draft());
      final paid = await repository.payOrder(created.id, PaymentMethod.qris);
      expect(paid.status, OrderStatus.paid);
      expect(paid.paymentMethod, PaymentMethod.qris);
      expect(paid.paidAtLabel, isNotNull);

      final received = await repository.confirmOrderReceived(created.id);
      expect(received.status, OrderStatus.received);
    });

    test('pesanan terisolasi per userId', () async {
      final firestore = FakeFirebaseFirestore();
      final owner = FirestoreOrderRepository(firestore, 'user-1');
      final other = FirestoreOrderRepository(firestore, 'user-2');

      await owner.createOrder(_draft());

      expect(await owner.getOrders(), hasLength(1));
      expect(await other.getOrders(), isEmpty);
    });
  });

  group('FirestoreNotificationRepository', () {
    Future<FakeFirebaseFirestore> seeded() async {
      final firestore = FakeFirebaseFirestore();
      const items = [
        NotificationItem(
          id: 'N1',
          title: 'Cucian selesai',
          message: 'Sudah selesai.',
          timeLabel: '17.30 WIB',
          groupLabel: 'HARI INI',
          kind: NotificationKind.finished,
          orderId: 'LK-1',
        ),
        NotificationItem(
          id: 'N2',
          title: 'Tagihan siap',
          message: 'Silakan bayar.',
          timeLabel: '15.10 WIB',
          groupLabel: 'HARI INI',
          kind: NotificationKind.billReady,
          actionLabel: 'Bayar Sekarang',
        ),
      ];
      for (final item in items) {
        await firestore.collection('notifications').doc(item.id).set({
          ...FirestoreNotificationRepository.notificationToMap(item, 'user-1'),
          'createdAt': Timestamp.fromDate(DateTime(2026, 1, 1)),
        });
      }
      return firestore;
    }

    test('getNotifications memetakan dokumen dengan benar', () async {
      final firestore = await seeded();
      final repository = FirestoreNotificationRepository(firestore, 'user-1');

      final items = await repository.getNotifications();

      expect(items, hasLength(2));
      expect(
        items.map((item) => item.kind),
        containsAll([NotificationKind.finished, NotificationKind.billReady]),
      );
      expect(items.every((item) => !item.isRead), isTrue);
    });

    test('markAllNotificationsRead menandai semua sudah dibaca', () async {
      final firestore = await seeded();
      final repository = FirestoreNotificationRepository(firestore, 'user-1');

      await repository.markAllNotificationsRead();

      final items = await repository.getNotifications();
      expect(items.every((item) => item.isRead), isTrue);
      expect(await repository.watchNotifications().first, hasLength(2));
    });
  });

  group('FirestoreLaundryRepository', () {
    test('getCustomer memakai default saat dokumen belum ada', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreLaundryRepository(firestore, 'user-1');

      final customer = await repository.getCustomer();

      expect(customer.name, 'Budi');
      expect(customer.points, 1450);
      expect(customer.address.detail, contains('Jl. Mayor Kusen'));
    });

    test('updateAddress menyimpan ke users/{uid}', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreLaundryRepository(firestore, 'user-1');
      await repository.getCustomer();

      const newAddress = Address(
        id: 'ADDR-001',
        label: 'Alamat Penjemputan',
        detail: 'Jl. Baru No. 1, Magelang',
      );
      final updated = await repository.updateAddress(newAddress);

      expect(updated.address.detail, newAddress.detail);
      final doc = await firestore.collection('users').doc('user-1').get();
      expect(doc.exists, isTrue);
      expect((doc.data()!['address'] as Map)['detail'], newAddress.detail);
    });

    test('submitOrder lewat repository gabungan terbaca di getOrders', () async {
      final firestore = FakeFirebaseFirestore();
      final repository = FirestoreLaundryRepository(firestore, 'user-1');

      final created = await repository.submitOrder(_draft());
      final orders = await repository.getOrders();
      final watched = await repository.watchOrders().first;

      expect(orders.map((order) => order.id), contains(created.id));
      expect(watched.map((order) => order.id), contains(created.id));
    });
  });
}

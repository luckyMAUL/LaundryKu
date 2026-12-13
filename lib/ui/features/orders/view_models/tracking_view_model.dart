import '../../../../domain/models/order_status.dart';
import '../../../../domain/repositories/laundry_repository.dart';
import 'base_order_view_model.dart';

class TrackingViewModel extends BaseOrderViewModel {
  TrackingViewModel(super.repository) : _repository = repository;

  final LaundryRepository _repository;

  static const _demoSteps = <OrderProgressStep>[
    OrderProgressStep(
      title: 'Dibayar',
      description: 'Pembayaran terverifikasi',
      timeLabel: 'Hari ini, 15.15 WIB',
      isCompleted: true,
    ),
    OrderProgressStep(
      title: 'Dikerjakan',
      description: 'Cucian sedang dicuci & disetrika',
      isCompleted: true,
      isActive: true,
    ),
    OrderProgressStep(
      title: 'Selesai',
      description: 'Pakaian rapi, wangi & dikemas higienis',
    ),
    OrderProgressStep(
      title: 'Diantar',
      description: 'Kurir mengantar pesanan ke alamat jemput',
    ),
    OrderProgressStep(
      title: 'Diterima',
      description: 'Konfirmasi penerimaan cucian oleh pelanggan',
    ),
  ];

  List<OrderProgressStep> get steps {
    if (order == null || order!.progress.isEmpty) return _demoSteps;
    return order!.progress;
  }

  bool get canConfirmReceived =>
      order?.status == OrderStatus.delivering ||
      order?.status == OrderStatus.received;

  bool get isReceived => order?.status == OrderStatus.received;

  Future<void> confirmReceived() async {
    final current = order;
    if (current == null) return;
    await runBusy(() async {
      order = await _repository.confirmOrderReceived(current.id);
    });
  }
}

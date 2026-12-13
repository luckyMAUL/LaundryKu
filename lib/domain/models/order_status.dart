enum OrderStatus {
  awaitingPickup,
  awaitingPayment,
  cashPending,
  paid,
  processing,
  ready,
  delivering,
  received,
}

extension OrderStatusX on OrderStatus {
  String get label {
    return switch (this) {
      OrderStatus.awaitingPickup => 'Menunggu Dijemput',
      OrderStatus.awaitingPayment => 'Menunggu Pembayaran',
      OrderStatus.cashPending => 'Menunggu Bayar Tunai',
      OrderStatus.paid => 'Dibayar',
      OrderStatus.processing => 'Dikerjakan',
      OrderStatus.ready => 'Selesai',
      OrderStatus.delivering => 'Diantar',
      OrderStatus.received => 'Diterima',
    };
  }

  bool get isPaid =>
      this == OrderStatus.paid ||
      this == OrderStatus.processing ||
      this == OrderStatus.ready ||
      this == OrderStatus.delivering ||
      this == OrderStatus.received;
}

class OrderProgressStep {
  const OrderProgressStep({
    required this.title,
    required this.description,
    this.timeLabel,
    this.isCompleted = false,
    this.isActive = false,
  });

  final String title;
  final String description;
  final String? timeLabel;
  final bool isCompleted;
  final bool isActive;
}

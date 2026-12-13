enum NotificationKind {
  delivering,
  finished,
  billReady,
  orderCreated,
  general,
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeLabel,
    required this.groupLabel,
    required this.kind,
    this.orderId,
    this.actionLabel,
    this.metaLabel,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeLabel;
  final String groupLabel;
  final NotificationKind kind;
  final String? orderId;
  final String? actionLabel;
  final String? metaLabel;
  final bool isRead;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      timeLabel: timeLabel,
      groupLabel: groupLabel,
      kind: kind,
      orderId: orderId,
      actionLabel: actionLabel,
      metaLabel: metaLabel,
      isRead: isRead ?? this.isRead,
    );
  }
}

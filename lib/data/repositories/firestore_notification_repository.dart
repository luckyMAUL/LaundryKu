import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/models/notification_item.dart';

/// Repository notifikasi berbasis Cloud Firestore.
///
/// Satu dokumen per notifikasi pada koleksi `notifications/{id}` dengan
/// field `userId` sebagai pemilik. Daftar dibaca real-time lewat
/// [watchNotifications]; pengurutan berdasarkan `createdAt` dilakukan di
/// sisi klien agar tidak membutuhkan composite index (Spark plan).
class FirestoreNotificationRepository {
  FirestoreNotificationRepository(this._firestore, this._userId);

  final FirebaseFirestore _firestore;
  final String _userId;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection('notifications');

  Query<Map<String, dynamic>> get _userNotifications =>
      _notifications.where('userId', isEqualTo: _userId);

  /// Daftar notifikasi sekali baca, terbaru dulu.
  Future<List<NotificationItem>> getNotifications() async {
    final snapshot = await _userNotifications.get();
    return _sortedDesc(snapshot);
  }

  /// Stream notifikasi real-time, urutan sama dengan [getNotifications].
  Stream<List<NotificationItem>> watchNotifications() {
    return _userNotifications.snapshots().map(_sortedDesc);
  }

  /// Menandai semua notifikasi belum dibaca menjadi sudah dibaca.
  Future<void> markAllNotificationsRead() async {
    final snapshot = await _userNotifications
        .where('isRead', isEqualTo: false)
        .get();
    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'isRead': true});
    }
    await batch.commit();
  }

  /// Menandai satu notifikasi sudah dibaca.
  Future<void> markNotificationRead(String notificationId) async {
    await _notifications.doc(notificationId).update({'isRead': true});
  }

  List<NotificationItem> _sortedDesc(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final docs = snapshot.docs;
    final items = docs.map(notificationFromDoc).toList();
    final createdAtById = <String, DateTime>{};
    for (final doc in docs) {
      final value = doc.data()['createdAt'];
      if (value is Timestamp) createdAtById[doc.id] = value.toDate();
    }
    items.sort(
      (a, b) => (createdAtById[b.id] ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(
            createdAtById[a.id] ?? DateTime.fromMillisecondsSinceEpoch(0),
          ),
    );
    return List.unmodifiable(items);
  }

  /// Memetakan model [NotificationItem] ke dokumen Firestore.
  static Map<String, dynamic> notificationToMap(
    NotificationItem item,
    String userId,
  ) {
    return {
      'userId': userId,
      'title': item.title,
      'message': item.message,
      'timeLabel': item.timeLabel,
      'groupLabel': item.groupLabel,
      'kind': item.kind.name,
      if (item.orderId != null) 'orderId': item.orderId,
      if (item.actionLabel != null) 'actionLabel': item.actionLabel,
      if (item.metaLabel != null) 'metaLabel': item.metaLabel,
      'isRead': item.isRead,
    };
  }

  /// Memetakan dokumen Firestore kembali ke model [NotificationItem].
  static NotificationItem notificationFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    return NotificationItem(
      id: doc.id,
      title: _asString(data['title'], ''),
      message: _asString(data['message'], ''),
      timeLabel: _asString(data['timeLabel'], ''),
      groupLabel: _asString(data['groupLabel'], ''),
      kind: _kindFromName(data['kind'] as String?),
      orderId: data['orderId'] as String?,
      actionLabel: data['actionLabel'] as String?,
      metaLabel: data['metaLabel'] as String?,
      isRead: data['isRead'] == true,
    );
  }

  static NotificationKind _kindFromName(String? name) {
    for (final kind in NotificationKind.values) {
      if (kind.name == name) return kind;
    }
    return NotificationKind.general;
  }

  static String _asString(Object? value, String fallback) {
    return value is String ? value : fallback;
  }
}

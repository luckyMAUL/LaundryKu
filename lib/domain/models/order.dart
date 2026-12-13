import 'customer.dart';
import 'laundry_service.dart';
import 'order_status.dart';
import 'payment_method.dart';

class Order {
  const Order({
    required this.id,
    required this.orderNumber,
    required this.service,
    required this.itemTypes,
    required this.weightKg,
    required this.estimatedPrice,
    required this.finalPrice,
    required this.pickupAddress,
    required this.pickupSchedule,
    required this.status,
    this.note,
    this.partnerName = 'LaundryKu Express Kemang',
    this.courierName = 'Budi Santoso',
    this.courierVehicle = 'Honda Vario',
    this.estimatedReadyLabel = 'Besok, 12.00 WIB',
    this.paymentMethod,
    this.paidAtLabel,
    this.proofPhotoCount = 3,
    this.progress = const [],
    this.isBillAvailable = true,
  });

  final String id;
  final String orderNumber;
  final LaundryService service;
  final List<LaundryItemType> itemTypes;
  final double weightKg;
  final int estimatedPrice;
  final int finalPrice;
  final Address pickupAddress;
  final String pickupSchedule;
  final OrderStatus status;
  final String? note;
  final String partnerName;
  final String courierName;
  final String courierVehicle;
  final String estimatedReadyLabel;
  final PaymentMethod? paymentMethod;
  final String? paidAtLabel;
  final int proofPhotoCount;
  final List<OrderProgressStep> progress;
  final bool isBillAvailable;

  String get weightLabel => '${weightKg.toStringAsFixed(1).replaceAll('.', ',')} kg';

  String get itemTypesLabel =>
      itemTypes.map((item) => item.label).join(', ');

  String get serviceAndItemsLabel => '${service.name} • $itemTypesLabel';

  Order copyWith({
    String? id,
    String? orderNumber,
    LaundryService? service,
    List<LaundryItemType>? itemTypes,
    double? weightKg,
    int? estimatedPrice,
    int? finalPrice,
    Address? pickupAddress,
    String? pickupSchedule,
    OrderStatus? status,
    String? note,
    String? partnerName,
    String? courierName,
    String? courierVehicle,
    String? estimatedReadyLabel,
    PaymentMethod? paymentMethod,
    String? paidAtLabel,
    int? proofPhotoCount,
    List<OrderProgressStep>? progress,
    bool? isBillAvailable,
  }) {
    return Order(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      service: service ?? this.service,
      itemTypes: itemTypes ?? this.itemTypes,
      weightKg: weightKg ?? this.weightKg,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupSchedule: pickupSchedule ?? this.pickupSchedule,
      status: status ?? this.status,
      note: note ?? this.note,
      partnerName: partnerName ?? this.partnerName,
      courierName: courierName ?? this.courierName,
      courierVehicle: courierVehicle ?? this.courierVehicle,
      estimatedReadyLabel: estimatedReadyLabel ?? this.estimatedReadyLabel,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paidAtLabel: paidAtLabel ?? this.paidAtLabel,
      proofPhotoCount: proofPhotoCount ?? this.proofPhotoCount,
      progress: progress ?? this.progress,
      isBillAvailable: isBillAvailable ?? this.isBillAvailable,
    );
  }
}

class OrderDraft {
  const OrderDraft({
    required this.service,
    required this.itemTypes,
    required this.weightKg,
    required this.pickupAddress,
    required this.pickupSchedule,
    this.note,
  });

  final LaundryService service;
  final List<LaundryItemType> itemTypes;
  final double weightKg;
  final Address pickupAddress;
  final String pickupSchedule;
  final String? note;
}

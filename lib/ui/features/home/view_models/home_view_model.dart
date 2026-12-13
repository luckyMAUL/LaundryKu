import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/customer.dart';
import '../../../../domain/models/laundry_service.dart';
import '../../../../domain/models/order.dart';
import '../../../../domain/repositories/laundry_repository.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._repository);

  static const estimatedWeightKg = 3.0;
  static const defaultPickupSchedule = 'Hari ini, 14.00 - 16.00';

  final LaundryRepository _repository;

  Customer? _customer;
  List<LaundryService> _services = const [];
  List<LaundryItemType> _itemTypes = const [];
  String? _selectedServiceId;
  final Set<String> _selectedItemTypeIds = {};
  String _note = '';
  bool _isLoading = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  Customer? get customer => _customer;
  List<LaundryService> get services => _services;
  List<LaundryItemType> get itemTypes => _itemTypes;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get note => _note;

  LaundryService? get selectedService {
    if (_services.isEmpty) return null;
    for (final service in _services) {
      if (service.id == _selectedServiceId) return service;
    }
    return _services.first;
  }

  Set<String> get selectedItemTypeIds =>
      Set<String>.unmodifiable(_selectedItemTypeIds);

  List<LaundryItemType> get selectedItemTypes => _itemTypes
      .where((item) => _selectedItemTypeIds.contains(item.id))
      .toList(growable: false);

  int get estimatedTotal =>
      (selectedService?.pricePerKg ?? 0) * estimatedWeightKg.round();

  String get pickupSchedule => defaultPickupSchedule;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object>([
        _repository.getCustomer(),
        _repository.getServices(),
        _repository.getItemTypes(),
      ]);
      _customer = results[0] as Customer;
      _services = results[1] as List<LaundryService>;
      _itemTypes = results[2] as List<LaundryItemType>;

      _selectedServiceId ??=
          _popularServiceId() ?? _firstServiceId();

      if (_selectedItemTypeIds.isEmpty) {
        final defaults = _itemTypes.take(2);
        _selectedItemTypeIds.addAll(defaults.map((item) => item.id));
      }
    } catch (_) {
      _errorMessage = 'Gagal memuat data. Coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectService(String serviceId) {
    if (_selectedServiceId == serviceId) return;
    _selectedServiceId = serviceId;
    _errorMessage = null;
    notifyListeners();
  }

  void toggleItemType(String itemTypeId) {
    if (_selectedItemTypeIds.contains(itemTypeId)) {
      if (_selectedItemTypeIds.length == 1) {
        _errorMessage = 'Pilih minimal satu jenis cucian.';
        notifyListeners();
        return;
      }
      _selectedItemTypeIds.remove(itemTypeId);
    } else {
      _selectedItemTypeIds.add(itemTypeId);
    }
    _errorMessage = null;
    notifyListeners();
  }

  void updateNote(String value) {
    _note = value;
  }

  Future<Order?> submitOrder() async {
    final service = selectedService;
    final items = selectedItemTypes;
    final customer = _customer;

    if (service == null || items.isEmpty || customer == null) {
      _errorMessage = 'Lengkapi layanan dan jenis cucian terlebih dahulu.';
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      return await _repository.submitOrder(
        OrderDraft(
          service: service,
          itemTypes: items,
          weightKg: estimatedWeightKg,
          pickupAddress: customer.address,
          pickupSchedule: defaultPickupSchedule,
          note: _note.trim().isEmpty ? null : _note.trim(),
        ),
      );
    } catch (_) {
      _errorMessage = 'Pesanan gagal dikirim. Coba lagi.';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void showPromoClaimed() {
    _errorMessage = null;
    notifyListeners();
  }

  String? _popularServiceId() {
    for (final service in _services) {
      if (service.isPopular) return service.id;
    }
    return null;
  }

  String? _firstServiceId() {
    if (_services.isEmpty) return null;
    return _services.first.id;
  }
}

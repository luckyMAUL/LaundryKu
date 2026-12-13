import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/customer.dart';
import '../../../../domain/repositories/laundry_repository.dart';

class ProfileAddressViewModel extends ChangeNotifier {
  ProfileAddressViewModel(this._repository);

  final LaundryRepository _repository;

  Customer? customer;
  bool isLoading = false;
  bool isSaving = false;
  String? errorMessage;
  String? savedMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      customer = await _repository.getCustomer();
    } catch (_) {
      errorMessage = 'Gagal memuat alamat. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save(String detail) async {
    final current = customer;
    if (current == null) return false;
    final trimmed = detail.trim();
    if (trimmed.isEmpty) {
      errorMessage = 'Alamat tidak boleh kosong.';
      notifyListeners();
      return false;
    }

    isSaving = true;
    errorMessage = null;
    savedMessage = null;
    notifyListeners();

    try {
      customer = await _repository.updateAddress(
        current.address.copyWith(detail: trimmed),
      );
      savedMessage = 'Alamat penjemputan berhasil diperbarui.';
      return true;
    } catch (_) {
      errorMessage = 'Gagal menyimpan alamat. Coba lagi.';
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}

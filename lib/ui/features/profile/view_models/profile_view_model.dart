import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/customer.dart';
import '../../../../domain/repositories/laundry_repository.dart';

class ProfileViewModel extends ChangeNotifier {
  ProfileViewModel(this._repository);

  final LaundryRepository _repository;

  Customer? customer;
  bool isLoading = false;
  bool isLoggingOut = false;
  String? errorMessage;

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      customer = await _repository.getCustomer();
    } catch (_) {
      errorMessage = 'Gagal memuat profil. Coba lagi.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    isLoggingOut = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    isLoggingOut = false;
    notifyListeners();
  }
}

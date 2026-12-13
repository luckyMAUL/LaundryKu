import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'data/repositories/mock_laundry_repository.dart';
import 'domain/repositories/laundry_repository.dart';

void main() {
  runApp(
    Provider<LaundryRepository>(
      create: (_) => MockLaundryRepository(),
      child: const LaundryKuApp(),
    ),
  );
}

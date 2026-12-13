import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:laundryku/app/app.dart';
import 'package:laundryku/data/repositories/mock_laundry_repository.dart';
import 'package:laundryku/domain/repositories/laundry_repository.dart';

void main() {
  testWidgets('renders home route and bottom navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      Provider<LaundryRepository>(
        create: (_) => MockLaundryRepository(),
        child: const LaundryKuApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Pesanan'), findsWidgets);
    expect(find.text('Notifikasi'), findsWidgets);
    expect(find.text('Profil'), findsWidgets);
  });
}

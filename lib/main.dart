import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'data/repositories/firestore_laundry_repository.dart';
import 'data/repositories/mock_laundry_repository.dart';
import 'domain/repositories/laundry_repository.dart';
import 'firebase_options.dart';

/// Paksa mode mock dengan `--dart-define=USE_FIREBASE=false`.
const _useFirebase = bool.fromEnvironment('USE_FIREBASE', defaultValue: true);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = await _createRepository();

  runApp(
    Provider<LaundryRepository>.value(
      value: repository,
      child: const LaundryKuApp(),
    ),
  );
}

/// Membuat repository Firestore bila Firebase berhasil diinisialisasi dan
/// sign-in anonim berhasil; selain itu fallback ke mock agar aplikasi tetap
/// berjalan (mis. database Firestore belum dibuat di Console).
Future<LaundryRepository> _createRepository() async {
  if (!_useFirebase) return MockLaundryRepository();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    final credential = await FirebaseAuth.instance.signInAnonymously();
    final userId = credential.user?.uid;
    if (userId == null) return MockLaundryRepository();

    return FirestoreLaundryRepository(FirebaseFirestore.instance, userId);
  } catch (error) {
    debugPrint('Firebase tidak tersedia, beralih ke data mock: $error');
    return MockLaundryRepository();
  }
}

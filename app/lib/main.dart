import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'data/auth/auth_service.dart';
import 'data/crypto/crypto.dart';
import 'data/storage/secure_store.dart';
import 'features/onboarding/onboarding_providers.dart';
import 'features/onboarding/setup_widgets.dart';

/// Run against the mock hub:
///   flutter run --dart-define=RELAY_URL=http://10.0.2.2:8080 --dart-define=LOCAL_HUBS=HUB-DEV001=10.0.2.2:8443
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  final store = DeviceSecureStore();

  var installId = await store.read('install_id');
  if (installId == null) {
    installId = base32Encode(randomBytes(10));
    await store.write('install_id', installId);
  }

  // Firebase sign-in plugs in here once the Firebase project exists (see README).
  if (!config.devAuth) throw StateError('Only AUTH=dev is available until Firebase is configured.');
  final auth = DevAuthService(store);
  await auth.init();

  runApp(ProviderScope(
    overrides: [
      appConfigProvider.overrideWithValue(config),
      secureStoreProvider.overrideWithValue(store),
      authServiceProvider.overrideWithValue(auth),
      installIdProvider.overrideWithValue(installId),
      qrScannerBuilderProvider.overrideWithValue(mobileQrScanner),
    ],
    child: const SconceApp(),
  ));
}

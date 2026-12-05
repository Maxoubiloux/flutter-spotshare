import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/core/di/core_providers.dart';
import 'package:spotshare/core/di/firebase_providers.dart';
import 'package:spotshare/firebase_options.dart';

// Compile-time values injected with `--dart-define-from-file=env/<env>.json`.
const useEmulators = bool.fromEnvironment('USE_EMULATORS');
// 10.0.2.2 is the host machine as seen from the Android emulator.
const emulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: '10.0.2.2',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // App Check proves to our Cloud Functions that calls come from the genuine
  // app (geocoding uses a paid key). Debug builds use the debug provider:
  // its token, printed in the logs, is registered in the Firebase console.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerApple: kDebugMode
        ? const AppleDebugProvider()
        : const AppleDeviceCheckProvider(),
  );
  // Never talk to the emulators from a release build, whatever the env file says.
  if (kDebugMode && useEmulators) {
    await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
    await FirebaseStorage.instance.useStorageEmulator(emulatorHost, 9199);
    FirebaseFunctions.instanceFor(region: firebaseFunctionsRegion)
        .useFunctionsEmulator(emulatorHost, 5001);
  }
  // Loaded once here so that sharedPreferencesProvider can stay synchronous.
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const SpotShareApp(),
    ),
  );
}

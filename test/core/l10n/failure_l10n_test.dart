import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/l10n/failure_l10n.dart';
import 'package:spotshare/core/widgets/app_error_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  /// Displays the translated message of [failure] in [locale].
  Future<void> pumpMessage(
    WidgetTester tester,
    Failure failure,
    Locale locale,
  ) {
    return tester.pumpApp(
      Builder(builder: (context) => Text(failure.toMessage(context))),
      locale: locale,
    );
  }

  testWidgets('NetworkFailure is translated in french and english', (
    tester,
  ) async {
    await pumpMessage(tester, const NetworkFailure(), const Locale('fr'));
    expect(find.text('Pas de connexion réseau'), findsOneWidget);

    await pumpMessage(tester, const NetworkFailure(), const Locale('en'));
    expect(find.text('No network connection'), findsOneWidget);
  });

  testWidgets('each failure variant has its own message', (tester) async {
    const expected = {
      NetworkFailure(): 'Pas de connexion réseau',
      PermissionFailure(): 'Action non autorisée',
      NotFoundFailure(): 'Élément introuvable',
      ValidationFailure('title'): 'Données invalides',
      AuthFailure('wrong-password'): "Erreur d'authentification",
      UnknownFailure(): 'Une erreur est survenue',
    };
    for (final MapEntry(key: failure, value: message) in expected.entries) {
      await pumpMessage(tester, failure, const Locale('fr'));
      expect(find.text(message), findsOneWidget, reason: '$failure');
    }
  });

  testWidgets('ValidationFailure codes map to their validation message', (
    tester,
  ) async {
    const expected = {
      'title-length': 'Le titre doit contenir entre 3 et 80 caractères',
      'description-length': '2000 caractères maximum',
      'tags-count': '10 tags maximum',
      'photos-count': 'Ajoutez entre 1 et 6 photos',
      'location-required': 'Choisissez une localisation',
    };
    for (final MapEntry(key: code, value: message) in expected.entries) {
      await pumpMessage(tester, ValidationFailure(code), const Locale('fr'));
      expect(find.text(message), findsOneWidget, reason: code);
    }
  });

  testWidgets('auth codes map to their message', (tester) async {
    const expected = {
      ValidationFailure('email-invalid'): 'Email invalide',
      ValidationFailure('password-too-short'): '8 caractères minimum',
      ValidationFailure('display-name-length'): 'Entre 2 et 40 caractères',
      AuthFailure('invalid-credential'): 'Email ou mot de passe incorrect',
      AuthFailure('email-already-in-use'): 'Cet email est déjà utilisé',
      AuthFailure('too-many-requests'):
          'Trop de tentatives, réessayez plus tard',
    };
    for (final MapEntry(key: failure, value: message) in expected.entries) {
      await pumpMessage(tester, failure, const Locale('fr'));
      expect(find.text(message), findsOneWidget, reason: '$failure');
    }
  });

  testWidgets('location codes map to their message', (tester) async {
    const expected = {
      PermissionFailure('location-denied'):
          'Autorisez la localisation pour utiliser votre position',
      PermissionFailure('location-disabled'):
          "Activez la localisation de l'appareil",
      NetworkFailure('location-timeout'): 'Position indisponible',
    };
    for (final MapEntry(key: failure, value: message) in expected.entries) {
      await pumpMessage(tester, failure, const Locale('fr'));
      expect(find.text(message), findsOneWidget, reason: '$failure');
    }
  });

  testWidgets('media permission codes map to their message', (tester) async {
    await pumpMessage(
      tester,
      const PermissionFailure('camera-denied'),
      const Locale('fr'),
    );
    expect(find.text("L'accès à l'appareil photo est refusé"), findsOneWidget);

    await pumpMessage(
      tester,
      const PermissionFailure('gallery-denied'),
      const Locale('en'),
    );
    expect(find.text('Photo access is denied'), findsOneWidget);
  });

  testWidgets('AppErrorView shows the translated failure', (tester) async {
    await tester.pumpApp(const AppErrorView(error: NotFoundFailure()));
    expect(find.text('Élément introuvable'), findsOneWidget);

    await tester.pumpApp(AppErrorView(error: Exception('raw')));
    expect(find.text('Une erreur est survenue'), findsOneWidget);
  });
}

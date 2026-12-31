import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/app.dart';
import 'package:spotshare/features/auth/domain/entities/app_user.dart';
import 'package:spotshare/features/auth/presentation/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/pages/login_page.dart';
import 'package:spotshare/features/feed/presentation/feed_providers.dart';
import 'package:spotshare/features/feed/presentation/pages/feed_page.dart';
import 'package:spotshare/features/spot/presentation/spot_providers.dart';
import 'package:spotshare/features/spot_detail/presentation/pages/spot_detail_page.dart';

import '../../helpers/app_overrides.dart';
import '../../helpers/fixtures.dart';

void main() {
  late StreamController<Uri> links;
  late StreamController<AppUser?> auth;

  setUp(() {
    links = StreamController<Uri>();
    auth = StreamController<AppUser?>();
  });
  tearDown(() async {
    await links.close();
    await auth.close();
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(links: links.stream),
          authStateProvider.overrideWith((ref) => auth.stream),
          feedProvider.overrideWith((ref) => Stream.value(const [])),
          // Missing spot: the page needs no other data.
          spotProvider('abc').overrideWithValue(const AsyncData(null)),
        ],
        child: const SpotShareApp(),
      ),
    );
  }

  testWidgets('a link opens the spot, with a way back to the feed', (
    tester,
  ) async {
    await pumpApp(tester);
    auth.add(fakeUser);
    await tester.pumpAndSettle();

    links.add(Uri.parse('spotshare://spot/abc'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SpotDetailPage>(find.byType(SpotDetailPage)).spotId,
      'abc',
    );

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(FeedPage), findsOneWidget);
  });

  testWidgets('signed out, the spot opens after login', (tester) async {
    await pumpApp(tester);
    links.add(Uri.parse('spotshare://spot/abc'));
    auth.add(null);
    await tester.pumpAndSettle();
    expect(find.byType(LoginPage), findsOneWidget);

    auth.add(fakeUser);
    await tester.pumpAndSettle();
    expect(find.byType(SpotDetailPage), findsOneWidget);
  });
}

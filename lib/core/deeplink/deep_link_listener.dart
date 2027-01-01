import 'package:app_links/app_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/deeplink/deep_link_parser.dart';
import 'package:spotshare/core/router/app_router.dart';

/// Links that open the app: first the one that started it (app closed),
/// then those received while it runs. Overridden in tests.
final incomingLinksProvider = Provider<Stream<Uri>>((ref) => _incomingLinks());

Stream<Uri> _incomingLinks() async* {
  final links = AppLinks();
  final initial = await links.getInitialLink();
  if (initial != null) yield initial;
  yield* links.uriLinkStream;
}

/// Opens the spot of each incoming link. Not `autoDispose`: started in
/// `app.dart`, it lives as long as the app.
///
/// Signed out, the router redirects to `/login?from=/spot/<id>` and comes
/// back to the spot after login (see `computeRedirect`).
final deepLinkListenerProvider = Provider<void>((ref) {
  final subscription = ref.watch(incomingLinksProvider).listen((uri) {
    final path = parseDeepLink(uri, host: deepLinkHost);
    if (path != null) ref.read(appRouterProvider).go(path);
  });
  ref.onDispose(subscription.cancel);
});

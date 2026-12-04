import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/widgets/responsive_scaffold.dart';
import 'package:spotshare/core/widgets/window_size.dart';

import '../../helpers/pump_app.dart';

void main() {
  const destinations = [
    AppDestination(
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: 'A',
    ),
    AppDestination(
      icon: Icons.map_outlined,
      selectedIcon: Icons.map,
      label: 'B',
    ),
  ];

  /// Sets the logical screen size (devicePixelRatio 1 => 1 px = 1 dp).
  void setScreenSize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpScaffold(WidgetTester tester) {
    return tester.pumpApp(
      ResponsiveScaffold(
        destinations: destinations,
        selectedIndex: 0,
        onDestinationSelected: (_) {},
        body: const Text('body'),
      ),
    );
  }

  testWidgets('uses NavigationBar under 600 dp', (tester) async {
    setScreenSize(tester, const Size(599, 800));
    await pumpScaffold(tester);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('body'), findsOneWidget);
  });

  testWidgets('uses NavigationRail from 600 dp', (tester) async {
    setScreenSize(tester, const Size(600, 1000));
    await pumpScaffold(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('body'), findsOneWidget);
  });

  test('WindowSize.fromWidth follows Material 3 breakpoints', () {
    expect(WindowSize.fromWidth(599), WindowSize.compact);
    expect(WindowSize.fromWidth(600), WindowSize.medium);
    expect(WindowSize.fromWidth(839), WindowSize.medium);
    expect(WindowSize.fromWidth(840), WindowSize.expanded);
  });
}

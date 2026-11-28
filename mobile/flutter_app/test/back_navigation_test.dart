import 'package:cutawan_mobile/screens/home_shell/navigation_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _BackHarness extends StatefulWidget {
  const _BackHarness();

  @override
  State<_BackHarness> createState() => _BackHarnessState();
}

class _BackHarnessState extends State<_BackHarness> {
  int selectedIndex = 2;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: CutawanBackNavigationScope(
        canPop: selectedIndex == 0,
        onBlockedPop: () => setState(() => selectedIndex = 0),
        child: Scaffold(
          body: Center(child: Text('tab-$selectedIndex')),
        ),
      ),
    );
  }
}

void main() {
  testWidgets('Back from an inner tab returns to the home tab', (tester) async {
    await tester.pumpWidget(const _BackHarness());
    expect(find.text('tab-2'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('tab-0'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });

  testWidgets('Home tab remains eligible for the normal app back action', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: CutawanBackNavigationScope(
          canPop: true,
          onBlockedPop: () => fail('The home tab must not intercept normal exit.'),
          child: const Scaffold(body: Text('home-tab')),
        ),
      ),
    );

    final scope = tester.widget<PopScope<void>>(
      find.byType(PopScope<void>),
    );
    expect(scope.canPop, isTrue);
  });
}

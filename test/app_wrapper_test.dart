import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_judge/simple_views/about_view.dart';
import 'package:pocket_judge/widgets/app_wrapper.dart';

void main() {
  testWidgets('AppWrapper fits portrait and landscape safe areas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    const safeInsets = FakeViewPadding(left: 24, right: 24, bottom: 24);
    tester.view.padding = safeInsets;
    tester.view.viewPadding = safeInsets;

    for (final size in [const Size(390, 844), const Size(844, 390)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(
          home: AppWrapper(
            title: 'Test',
            searchBar: const SizedBox(height: 40),
            fab: FloatingActionButton(onPressed: () {}),
            body: ListView.builder(
              key: const ValueKey('content-list'),
              itemCount: 20,
              itemBuilder: (context, index) => Text('Item $index'),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getTopLeft(find.byType(Scaffold)).dx, 0);
      expect(tester.getSize(find.byType(Scaffold)).width, size.width);
      expect(
        tester.getSize(find.byKey(const ValueKey('appbar-background'))).width,
        size.width,
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('body-background'))).width,
        size.width,
      );
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('content-list'))).dx,
        36,
      );
      expect(
        tester
            .getRect(find.byType(FloatingActionButton))
            .overlaps(
              tester.getRect(find.byKey(const ValueKey('content-list'))),
            ),
        isFalse,
      );
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.view.resetViewPadding();
  });

  testWidgets('About content scrolls in short landscape layouts', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(844, 390);

    await tester.pumpWidget(const MaterialApp(home: AboutView(title: 'About')));

    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

import 'package:flutter/widgets.dart' show Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/home/scene_store.dart';
import 'package:snow_globe/main.dart';
import 'package:snow_globe/motion/motion_source.dart';

class _BrokenStore implements SceneStore {
  @override
  Future<String?> load() => Future.error(StateError('no storage'));

  @override
  Future<void> save(String id) => Future.error(StateError('no storage'));
}

void main() {
  Future<void> open(WidgetTester tester, SceneStore store) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SnowGlobeApp(motion: const NoMotionSource(), store: store),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('opens on the saved city', (tester) async {
    await open(tester, MemorySceneStore('tokyo'));
    expect(find.text('Tokyo'), findsOneWidget);
    expect(find.text('JAPAN'), findsOneWidget);
  });

  testWidgets('shakes, stirs, and switches city from the menu', (tester) async {
    final store = MemorySceneStore();
    await open(tester, store);
    expect(find.text('Paris'), findsOneWidget);

    await tester.tap(find.byTooltip('Shake'));
    await tester.drag(
      find.bySemanticsLabel(RegExp('Snow globe of Paris')),
      const Offset(80, 0),
    );
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byTooltip('Scenes'));
    // The globe animates forever, so pump a fixed time instead of settling:
    // one frame to push the sheet, then let its open animation finish.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Choose a city'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Rome, Italy'));
    // One frame to close the sheet, one for the new city, one to finish.
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Rome'), findsOneWidget);
    expect(find.text('ITALY'), findsOneWidget);
    expect(store.value, 'rome');
    expect(tester.takeException(), isNull);
  });

  testWidgets('works without storage', (tester) async {
    await open(tester, _BrokenStore());
    expect(find.text('Paris'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

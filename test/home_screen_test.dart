import 'package:flutter/widgets.dart' show EditableText, Size;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/gift/gift_link.dart';
import 'package:snow_globe/home/scene_store.dart';
import 'package:snow_globe/main.dart';
import 'package:snow_globe/motion/motion_source.dart';

class _FakePermission implements MotionPermission {
  _FakePermission({required this.grant});

  final bool grant;
  bool asked = false;

  @override
  bool get needsRequest => !asked || !grant;

  @override
  Future<bool> request() async {
    asked = true;
    return grant;
  }
}

class _BrokenStore implements SceneStore {
  @override
  Future<String?> load() => Future.error(StateError('no storage'));

  @override
  Future<void> save(String id) => Future.error(StateError('no storage'));
}

void main() {
  Future<void> open(
    WidgetTester tester,
    SceneStore store, {
    Gift? gift,
    MotionPermission permission = const NoPermissionNeeded(),
  }) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SnowGlobeApp(
        motion: const NoMotionSource(),
        store: store,
        gift: gift,
        permission: permission,
      ),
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

  testWidgets('a gift link opens its city with the message', (tester) async {
    final store = MemorySceneStore('paris');
    await open(
      tester,
      store,
      gift: const Gift(cityId: 'ottawa', message: 'Happy holidays!'),
    );
    expect(find.text('Ottawa'), findsOneWidget);
    expect(find.text('Happy holidays!'), findsOneWidget);
    await tester.tap(find.byTooltip('Close message'));
    await tester.pump();
    expect(find.text('Happy holidays!'), findsNothing);
    // The gift does not replace the user's own saved city.
    expect(store.value, 'paris');
  });

  testWidgets('switching city hides the gift message', (tester) async {
    await open(
      tester,
      MemorySceneStore(),
      gift: const Gift(cityId: 'ottawa', message: 'Happy holidays!'),
    );
    await tester.tap(find.byTooltip('Scenes'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.bySemanticsLabel('Rome, Italy'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Rome'), findsOneWidget);
    expect(find.text('Happy holidays!'), findsNothing);
  });

  testWidgets('Send copies a link to the current city', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await open(tester, MemorySceneStore('berlin'));
    await tester.tap(find.byTooltip('Send'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.enterText(find.byType(EditableText), 'Frohe Weihnachten');
    await tester.tap(find.text('Copy link'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final gift = GiftLink.parse(Uri.parse(copied!))!;
    expect(gift.cityId, 'berlin');
    expect(gift.message, 'Frohe Weihnachten');
    expect(find.text('Link copied. Paste it in a message.'), findsOneWidget);
  });

  testWidgets('Enable motion shows only when needed and hides once granted', (
    tester,
  ) async {
    await open(tester, MemorySceneStore());
    expect(find.text('Enable motion'), findsNothing);

    final permission = _FakePermission(grant: true);
    await open(tester, MemorySceneStore(), permission: permission);
    await tester.tap(find.text('Enable motion'));
    await tester.pump();
    expect(permission.asked, isTrue);
    expect(find.text('Enable motion'), findsNothing);
  });

  testWidgets('a refused permission explains the other controls', (
    tester,
  ) async {
    await open(
      tester,
      MemorySceneStore(),
      permission: _FakePermission(grant: false),
    );
    await tester.tap(find.text('Enable motion'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text('Motion is off. You can still drag or tap Shake.'),
      findsOneWidget,
    );
  });
}

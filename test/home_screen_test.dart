import 'package:flutter_test/flutter_test.dart';
import 'package:snow_globe/main.dart';
import 'package:snow_globe/motion/motion_source.dart';

void main() {
  testWidgets('shows the globe and shakes it from the button', (tester) async {
    await tester.pumpWidget(const SnowGlobeApp(motion: NoMotionSource()));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Snow Globe'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Snow globe')), findsOneWidget);

    await tester.tap(find.text('Shake'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.drag(
      find.bySemanticsLabel(RegExp('Snow globe')),
      const Offset(80, 0),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });
}

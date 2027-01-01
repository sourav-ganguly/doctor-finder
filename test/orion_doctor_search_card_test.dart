import 'package:doctor_finder/features/doctor_finder/data/dhaka_areas.dart';
import 'package:doctor_finder/features/doctor_finder/widgets/orion_doctor_search_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pumpCard(
  WidgetTester tester, {
  double width = 400,
  String? area,
  VoidCallback? onSearch,
}) async {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: width,
            child: OrionDoctorSearchCard(
              controller: controller,
              selectedArea: area,
              onAreaChanged: (_) {},
              onSearchPressed: onSearch ?? () {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final field = find.byType(TextField);
  final send = find.byTooltip('Search doctors');

  test('area picker lists only major Dhaka areas', () {
    expect(dhakaAreas.length, inInclusiveRange(10, 15));
    expect(dhakaAreas,
        containsAll(['Uttara', 'Mirpur', 'Bashundhara', 'Gulshan']));
    expect(dhakaAreas, isNot(contains('Uttara East')));
    expect(dhakaAreas, isNot(contains('Mirpur DOHS')));
  });

  testWidgets('composer centers single-line text and both buttons',
      (tester) async {
    await pumpCard(tester, width: 760);
    final area = find.widgetWithText(TextButton, 'All Dhaka');
    Rect surface(Finder button) => tester.getRect(
          find.descendant(of: button, matching: find.byType(Material)),
        );

    for (final input in ['Cough', 'Cough\nHeadache']) {
      await tester.enterText(field, input);
      await tester.pumpAndSettle();
      final areaRect = surface(area);
      final sendRect = surface(find.byType(IconButton));
      expect(areaRect.height, sendRect.height);
      expect(areaRect.center.dy, sendRect.center.dy);
      if (!input.contains('\n')) {
        expect(tester.getCenter(find.byType(EditableText)).dy,
            closeTo(sendRect.center.dy, 0.5));
      }
    }
  }, variant: TargetPlatformVariant.all());

  for (final input in {
    'wrapped': List.filled(15, 'headache').join(' '),
    'explicit multiline': 'Headache\nFever\nCough\nFatigue\nChills',
  }.entries) {
    testWidgets('card grows for ${input.key} input and shrinks again',
        (tester) async {
      await pumpCard(tester);
      double height() =>
          tester.getSize(find.byType(OrionDoctorSearchCard)).height;

      await tester.enterText(field, 'Cough');
      await tester.pumpAndSettle();
      final shortHeight = height();

      await tester.enterText(field, input.value);
      await tester.pumpAndSettle();
      expect(height(), greaterThan(shortHeight));

      await tester.enterText(field, 'Cough');
      await tester.pumpAndSettle();
      expect(height(), shortHeight);
    });
  }

  testWidgets('hardware Enter sends once and Shift+Enter does not send',
      (tester) async {
    var searches = 0;
    await pumpCard(tester, onSearch: () => searches++);
    await tester.enterText(field, 'Cough');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(searches, 0);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(searches, 1);
  });

  testWidgets('input scrolls after six lines and keeps the controls below it',
      (tester) async {
    await pumpCard(tester, width: 760);
    await tester.enterText(field, List.filled(6, 'Example').join('\n'));
    await tester.pumpAndSettle();
    final height = tester.getSize(field).height;
    await tester.enterText(field, List.filled(20, 'Example').join('\n'));
    await tester.pumpAndSettle();
    expect(tester.getSize(field).height, height);
    expect(tester.getBottomLeft(field).dy,
        lessThanOrEqualTo(tester.getTopLeft(send).dy));
    expect(send.hitTestable(), findsOneWidget);
  });

  testWidgets('long selected area fits at narrow width', (tester) async {
    const area = 'Mohammadpur';
    await pumpCard(tester, width: 320, area: area);
    expect(tester.takeException(), isNull);
    expect(find.textContaining(area), findsOneWidget);
    expect(field.hitTestable(), findsOneWidget);
    expect(send.hitTestable(), findsOneWidget);
  });

  testWidgets('send is enabled only for nonblank input', (tester) async {
    var searches = 0;
    await pumpCard(tester, onSearch: () => searches++);
    final button = find.byWidgetPredicate(
      (widget) => widget is IconButton && widget.tooltip == 'Search doctors',
    );
    bool enabled() => tester.widget<IconButton>(button).onPressed != null;

    expect(enabled(), isFalse);
    await tester.enterText(field, 'Cough');
    await tester.pumpAndSettle();
    expect(enabled(), isTrue);
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(searches, 1);

    await tester.enterText(field, '  \n  ');
    await tester.pumpAndSettle();
    expect(enabled(), isFalse);
  });
}

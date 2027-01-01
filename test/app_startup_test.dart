import 'package:doctor_finder/features/doctor_finder/screens/doctor_finder_screen.dart';
import 'package:doctor_finder/main.dart' as app;
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app opens doctor search after the splash screen',
      (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.byType(DoctorFinderScreen), findsOneWidget);
    expect(find.byTooltip('Search doctors'), findsOneWidget);
  });
}

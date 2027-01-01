import 'package:doctor_finder/core/theme/app_theme.dart';
import 'package:doctor_finder/features/doctor_finder/models/doctor_data_model.dart';
import 'package:doctor_finder/features/doctor_finder/providers/doctor_provider.dart';
import 'package:doctor_finder/features/doctor_finder/repositories/doctor_repository.dart';
import 'package:doctor_finder/features/doctor_finder/screens/doctor_finder_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repository implements DoctorRepository {
  final searches = <String>[];

  @override
  Future<List<DoctorDataModel>> getDoctors({
    required String search,
    int skip = 0,
    int limit = 30,
  }) async {
    searches.add(search);
    return [
      DoctorDataModel(
        id: 1,
        name: 'Dr Khan',
        speciality: 'Medicine',
        educationalDegree: 'MBBS',
        description: '',
        title: 'Consultant',
        location: 'Dhaka',
        clinics: ['Clinic, Panthapath'],
        chambers: ['Chamber, MIRPUR-10'],
      ),
    ];
  }
}

void main() {
  testWidgets(
      'area filters the same symptom search and shows the matching address',
      (tester) async {
    final repository = _Repository();
    await tester.pumpWidget(ProviderScope(
      overrides: [doctorRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const DoctorFinderScreen(),
      ),
    ));
    await tester.pumpAndSettle();

    Future<void> select(String current, String next) async {
      await tester.tap(find.text(current));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
            of: find.byType(Dialog), matching: find.byType(TextField)),
        next.toLowerCase(),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(next));
      await tester.pumpAndSettle();
    }

    await tester.enterText(find.byType(TextField), ' Headache ');
    await select('All Dhaka', 'Mirpur');
    expect(repository.searches, isEmpty);
    await tester.tap(find.byTooltip('Search doctors'));
    await tester.pumpAndSettle();
    expect(find.text('Chamber, MIRPUR-10'), findsOneWidget);
    expect(find.text('Clinic, Panthapath'), findsNothing);

    await tester.tap(find.text('Dr Khan'));
    await tester.pumpAndSettle();
    expect(find.text('Chamber, MIRPUR-10'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await select('Mirpur', 'Uttara');
    expect(find.text('Dr Khan'), findsNothing);
    expect(find.text('No matching doctors in Uttara.'), findsOneWidget);
    await tester.tap(find.text('Show all Dhaka'));
    await tester.pumpAndSettle();
    expect(find.text('All Dhaka'), findsOneWidget);
    expect(find.text('Clinic, Panthapath'), findsOneWidget);
    expect(repository.searches, ['headache']);
  });
}

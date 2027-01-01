import 'package:doctor_finder/core/theme/app_theme.dart';
import 'package:doctor_finder/features/doctor_finder/models/doctor_data_model.dart';
import 'package:doctor_finder/features/doctor_finder/providers/doctor_provider.dart';
import 'package:doctor_finder/features/doctor_finder/repositories/doctor_repository.dart';
import 'package:doctor_finder/features/doctor_finder/screens/doctor_detail_screen.dart';
import 'package:doctor_finder/features/doctor_finder/screens/doctor_finder_screen.dart';
import 'package:doctor_finder/features/doctor_finder/widgets/orion_doctor_search_card.dart';
import 'package:doctor_finder/features/home/ui/home_screen.dart';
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
      DoctorDataModel(
        id: 2,
        name: 'Dr Ahmed',
        speciality: 'Medicine',
        educationalDegree: 'MBBS',
        description: '',
        title: 'Consultant',
        location: 'Dhaka',
        clinics: [],
        chambers: ['Chamber, Bashundhara'],
      ),
    ];
  }
}

void main() {
  for (final size in [const Size(1280, 900), const Size(375, 700)]) {
    testWidgets('logo and search stay centered until submission at $size',
        (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [doctorRepositoryProvider.overrideWithValue(_Repository())],
        child:
            MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
      ));
      await tester.pumpAndSettle();

      final page = tester.getRect(find.byType(DoctorFinderScreen));
      final header = find.byType(AppBar);
      final logo = find.descendant(of: header, matching: find.byType(Image));
      final search = find.byType(OrionDoctorSearchCard);
      void expectCentered() {
        final group =
            tester.getRect(header).expandToInclude(tester.getRect(search));
        expect(group.center, page.center);
        expect(tester.getCenter(logo).dx, page.center.dx);
        expect(tester.getCenter(search).dx, page.center.dx);
      }

      expectCentered();
      await tester.enterText(find.byType(TextField), 'Headache\nfor two days');
      await tester.pumpAndSettle();
      expectCentered();

      await tester.tap(find.byTooltip('Search doctors'));
      await tester.pumpAndSettle();
      expect(tester.getRect(header).top, page.top);
      expect(tester.getRect(search).top, tester.getRect(header).bottom);
      expect(tester.getRect(find.text('Dr Khan')).top,
          greaterThan(tester.getRect(search).bottom));
    });
  }

  testWidgets(
      'area selection leaves symptom results and practice addresses unchanged',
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

    void expectAllDoctors() {
      expect(find.text('Dr Khan'), findsOneWidget);
      expect(find.text('Clinic, Panthapath'), findsOneWidget);
      expect(find.text('Dr Ahmed'), findsOneWidget);
      expect(find.text('Chamber, Bashundhara'), findsOneWidget);
    }

    await tester.enterText(find.byType(TextField), ' Headache ');
    await select('All Dhaka', 'Mirpur');
    expect(repository.searches, isEmpty);
    await tester.tap(find.byTooltip('Search doctors'));
    await tester.pumpAndSettle();
    expect(find.text('Mirpur'), findsOneWidget);
    expectAllDoctors();

    expect(find.byIcon(Icons.phone), findsNothing);
    await tester.tap(find.text('Dr Khan'));
    await tester.pumpAndSettle();
    expect(find.text('Clinic, Panthapath'), findsOneWidget);
    expect(find.text('Phone'), findsNothing);
    expect(find.text('About'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await select('Mirpur', 'Uttara');
    expect(find.text('Uttara'), findsOneWidget);
    expectAllDoctors();
    await select('Uttara', 'All Dhaka');
    expect(find.text('All Dhaka'), findsOneWidget);
    expectAllDoctors();
    expect(repository.searches, ['headache']);
  });

  testWidgets('profile adapts to phone width and keeps long details readable',
      (tester) async {
    final doctor = DoctorDataModel(
      id: 3,
      name: 'Dr Shihan Mahmud Redwanul Huq',
      title: 'Associate Consultant, Internal Medicine & ICU',
      speciality: 'Internal Medicine',
      educationalDegree:
          'MBBS, MRCP (UK), MRCPE, Fellowship in Intensive Care Medicine (India)',
      location: 'Dhaka',
      clinics: ['Square Hospital, Panthapath'],
      chambers: [],
      phoneNumber: '0123456789',
      description: 'First paragraph.\n\nSecond paragraph.',
    );
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: DoctorDetailScreen(doctor: doctor),
    ));
    await tester.pumpAndSettle();

    final speciality = find.text('Speciality');
    final location = find.text('Location');
    expect(tester.getTopLeft(speciality).dy, tester.getTopLeft(location).dy);
    expect(tester.getSize(find.byType(Card)).width, lessThanOrEqualTo(760));
    expect(find.text(doctor.phoneNumber!), findsOneWidget);
    expect(find.text(doctor.educationalDegree), findsOneWidget);

    await tester.binding.setSurfaceSize(const Size(320, 640));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(location).dy,
        greaterThan(tester.getTopLeft(speciality).dy));
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text(doctor.description));
    await tester.pumpAndSettle();
    expect(find.text(doctor.description).hitTestable(), findsOneWidget);
  });
}

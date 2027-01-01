import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/doctor_data_model.dart';
import '../repositories/doctor_repository.dart';

final doctorRepositoryProvider = Provider((ref) => DoctorRepository());

final doctorSearchProvider = StateProvider<String>((ref) => '');

final doctorAreaProvider = StateProvider<String?>((ref) => null);

typedef DoctorMatch = ({DoctorDataModel doctor, String address});

final doctorMatchesProvider = Provider.autoDispose((ref) {
  final query = ref.watch(doctorSearchProvider);
  final area = ref.watch(doctorAreaProvider);
  final pattern = area == null
      ? null
      : RegExp('\\b${RegExp.escape(area)}\\b', caseSensitive: false);

  return ref.watch(doctorListProvider(query)).whenData((doctors) {
    final matches = <DoctorMatch>[];
    for (final doctor in doctors) {
      final addresses = [
        ...doctor.clinics,
        ...doctor.chambers,
        doctor.location
      ];
      final address = addresses
          .where((value) => pattern == null || pattern.hasMatch(value))
          .firstOrNull;
      if (address != null) matches.add((doctor: doctor, address: address));
      if (matches.length == 30) break;
    }
    return matches;
  });
});

final doctorListProvider = FutureProvider.autoDispose
    .family<List<DoctorDataModel>, String>((ref, query) async {
  developer.log(
    'Doctor search initiated with query: "$query"',
    name: 'DoctorProvider',
  );

  // If query is empty, return empty list immediately
  if (query.trim().isEmpty) {
    developer.log(
      'Empty query detected, returning empty list',
      name: 'DoctorProvider',
    );
    return [];
  }

  final repository = ref.read(doctorRepositoryProvider);
  final searchLower = query.toLowerCase();

  try {
    developer.log(
      'Fetching doctors from repository with query: $searchLower',
      name: 'DoctorProvider',
    );
    // The API randomizes each page and only filters by specialty. Request
    // enough for the current directory before applying the area and display cap.
    final results =
        await repository.getDoctors(search: searchLower, limit: 500);
    developer.log(
      'Successfully retrieved ${results.length} doctors for query: $searchLower',
      name: 'DoctorProvider',
    );
    return results;
  } catch (e, stackTrace) {
    developer.log(
      'Error fetching doctors',
      name: 'DoctorProvider',
      error: e.toString(),
      stackTrace: stackTrace,
    );
    throw Exception('Failed to fetch doctors: $e');
  }
});

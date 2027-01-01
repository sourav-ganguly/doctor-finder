import 'package:doctor_finder/common_ui/home_app_bar.dart';
import 'package:doctor_finder/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import '../models/doctor_data_model.dart';

class DoctorDetailScreen extends StatelessWidget {
  final DoctorDataModel doctor;

  const DoctorDetailScreen({
    super.key,
    required this.doctor,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final biography = doctor.description.trim();

    final profile = SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => _ProfileCard(
              doctor: doctor,
              wide: constraints.maxWidth >= 600,
            ),
          ),
          if (biography.isNotEmpty) ...[
            const SizedBox(height: 28),
            Semantics(
              header: true,
              child: Text('About', style: text.titleMedium),
            ),
            const SizedBox(height: 10),
            Text(
              biography,
              style: text.bodyLarge?.copyWith(
                height: 1.65,
                letterSpacing: 0.1,
                color: OrionColors.neutral800,
              ),
            ),
          ],
        ],
      ),
    );

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 792),
          child: CustomScrollView(
            slivers: [
              const OrionHomeAppBar(showBackButton: true),
              SliverToBoxAdapter(
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                  child: profile,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final DoctorDataModel doctor;
  final bool wide;

  const _ProfileCard({required this.doctor, required this.wide});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phone = doctor.phoneNumber?.trim() ?? '';
    final practice = [
      if (doctor.speciality.trim().isNotEmpty)
        _ProfileField(
            Icons.monitor_heart_outlined, 'Speciality', doctor.speciality),
      if (doctor.displayAddress.trim().isNotEmpty)
        _ProfileField(
            Icons.location_on_outlined, 'Location', doctor.displayAddress),
    ];
    final details = [
      if (wide && practice.length == 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [for (final field in practice) Expanded(child: field)],
        )
      else
        ...practice,
      if (doctor.educationalDegree.trim().isNotEmpty)
        _ProfileField(
            Icons.school_outlined, 'Qualifications', doctor.educationalDegree),
      if (phone.isNotEmpty) _ProfileField(Icons.phone_outlined, 'Phone', phone),
    ];

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(wide ? 24 : 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (wide) ...[
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: OrionColors.litmus100,
                    child: Icon(Icons.medical_services_outlined,
                        color: OrionColors.shapeBrand, size: 32),
                  ),
                  const SizedBox(width: 18),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          doctor.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: wide ? 26 : 22,
                            height: 1.25,
                          ),
                        ),
                      ),
                      if (doctor.title.trim().isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          doctor.title,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.primaryColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (details.isNotEmpty) ...[
              const Divider(height: 40, color: OrionColors.litmus100),
              Column(spacing: 18, children: details),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileField(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: OrionColors.shapeBrand),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: text.labelLarge
                      ?.copyWith(color: OrionColors.textSubheading)),
              const SizedBox(height: 3),
              Text(value, style: text.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}

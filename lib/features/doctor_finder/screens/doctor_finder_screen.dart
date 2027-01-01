import 'package:doctor_finder/common_ui/home_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/doctor_provider.dart';
import '../widgets/orion_doctor_list_item_card.dart';
import '../widgets/orion_doctor_search_card.dart';

class DoctorFinderScreen extends ConsumerStatefulWidget {
  const DoctorFinderScreen({super.key});

  @override
  ConsumerState<DoctorFinderScreen> createState() => _DoctorFinderScreenState();
}

class _DoctorFinderScreenState extends ConsumerState<DoctorFinderScreen> {
  late final _searchController = TextEditingController(
    text: ref.read(doctorSearchProvider),
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    if (query == ref.read(doctorSearchProvider)) {
      ref.invalidate(doctorListProvider(query));
    } else {
      ref.read(doctorSearchProvider.notifier).state = query;
    }
  }

  void _selectArea(String? area) {
    ref.read(doctorAreaProvider.notifier).state = area;
  }

  @override
  Widget build(BuildContext context) {
    final selectedArea = ref.watch(doctorAreaProvider);
    final matches = ref.watch(doctorMatchesProvider);
    final size = MediaQuery.sizeOf(context);
    final isDesktop = size.width >= 900 && size.height >= 600;

    Widget content(Widget child) {
      if (!isDesktop) return child;
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: child,
          ),
        ),
      );
    }

    Widget message(Widget child) => SliverToBoxAdapter(
          child: content(Padding(
            padding: const EdgeInsets.all(16),
            child: Center(child: child),
          )),
        );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            const OrionHomeAppBar(),
            SliverToBoxAdapter(
              child: content(
                OrionDoctorSearchCard(
                  controller: _searchController,
                  onSearchPressed: _handleSearch,
                  selectedArea: selectedArea,
                  onAreaChanged: _selectArea,
                ),
              ),
            ),
            matches.when(
              loading: () => message(const CircularProgressIndicator()),
              error: (error, stackTrace) => message(
                Text(
                  'Error: $error',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              data: (results) {
                if (results.isEmpty &&
                    ref.read(doctorSearchProvider).isNotEmpty) {
                  return message(Column(
                    children: [
                      Text(
                        selectedArea == null
                            ? 'No doctors matched your search.'
                            : 'No matching doctors in $selectedArea.',
                        textAlign: TextAlign.center,
                      ),
                      if (selectedArea != null)
                        TextButton(
                          onPressed: () => _selectArea(null),
                          child: const Text('Show all Dhaka'),
                        ),
                    ],
                  ));
                }
                return SliverList.builder(
                  itemCount: results.length,
                  itemBuilder: (context, index) => content(
                    OrionDoctorListItemCard(
                      doctor: results[index].doctor,
                      address: results[index].address,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

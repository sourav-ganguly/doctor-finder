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
    final query = ref.watch(doctorSearchProvider);
    final hasSearch = query.isNotEmpty;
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

    final searchBar = SliverToBoxAdapter(
      child: content(
        OrionDoctorSearchCard(
          controller: _searchController,
          onSearchPressed: _handleSearch,
          selectedArea: selectedArea,
          onAreaChanged: _selectArea,
        ),
      ),
    );

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: Center(
          child: CustomScrollView(
            shrinkWrap: !hasSearch,
            slivers: [
              const OrionHomeAppBar(),
              if (!hasSearch)
                SliverLayoutBuilder(
                  builder: (context, constraints) {
                    // Mirror the logo height and gap below the input to center it.
                    const gap = 24.0;
                    return SliverPadding(
                      padding: EdgeInsets.only(
                        top: gap,
                        bottom: constraints.precedingScrollExtent + gap,
                      ),
                      sliver: searchBar,
                    );
                  },
                )
              else ...[
                searchBar,
                ref.watch(doctorListProvider(query)).when(
                      loading: () => message(const CircularProgressIndicator()),
                      error: (error, stackTrace) => message(
                        Text(
                          'Error: $error',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error),
                        ),
                      ),
                      data: (results) {
                        if (results.isEmpty) {
                          return message(const Text(
                            'No doctors matched your search.',
                            textAlign: TextAlign.center,
                          ));
                        }
                        return SliverList.builder(
                          itemCount: results.length,
                          itemBuilder: (context, index) => content(
                            OrionDoctorListItemCard(doctor: results[index]),
                          ),
                        );
                      },
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

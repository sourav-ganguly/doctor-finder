import 'package:doctor_finder/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import '../data/dhaka_areas.dart';

const _allDhaka = 'All Dhaka';

class DhakaAreaPicker extends StatelessWidget {
  final String? selectedArea;
  final ValueChanged<String?> onAreaChanged;

  const DhakaAreaPicker({
    super.key,
    required this.selectedArea,
    required this.onAreaChanged,
  });

  String get label => selectedArea ?? _allDhaka;

  double preferredWidth(BuildContext context) {
    final labelWidth = TextPainter.computeWidth(
      text:
          TextSpan(text: label, style: Theme.of(context).textTheme.labelLarge),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    // Two 18px icons, the gap after the pin and horizontal button padding.
    return labelWidth.ceilToDouble() + 2 * 18 + 4 + 2 * 6;
  }

  Future<void> _pickArea(BuildContext context) async {
    final area = await showDialog<String>(
      context: context,
      builder: (_) => _AreaDialog(selectedArea: label),
    );
    if (context.mounted && area != null) {
      onAreaChanged(area == _allDhaka ? null : area);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Choose area: $label',
      child: TextButton(
        onPressed: () => _pickArea(context),
        style: TextButton.styleFrom(
          foregroundColor: OrionColors.textBody,
          textStyle: Theme.of(context).textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on_outlined,
                size: 18, color: OrionColors.shapeBrand),
            const SizedBox(width: 4),
            Flexible(
                child:
                    Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 18, color: OrionColors.shapeSecondary),
          ],
        ),
      ),
    );
  }
}

class _AreaDialog extends StatefulWidget {
  final String selectedArea;

  const _AreaDialog({required this.selectedArea});

  @override
  State<_AreaDialog> createState() => _AreaDialogState();
}

class _AreaDialogState extends State<_AreaDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final areas = [
      _allDhaka,
      if (widget.selectedArea != _allDhaka) widget.selectedArea,
      ...dhakaAreas.where((area) => area != widget.selectedArea),
    ].where((area) => area.toLowerCase().contains(_query)).toList();

    return Dialog(
      backgroundColor: OrionColors.surfaceBase,
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: 420,
        height: 480,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (text) => setState(() {
                        _query = text.trim().toLowerCase();
                      }),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search_rounded),
                        hintText: 'Search Dhaka areas',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: areas.isEmpty
                  ? const Center(child: Text('No matching areas'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: areas.length,
                      itemBuilder: (context, index) {
                        final area = areas[index];
                        final selected = widget.selectedArea == area;
                        return ListTile(
                          title: Text(area),
                          selected: selected,
                          selectedColor: OrionColors.textBrand,
                          selectedTileColor: OrionColors.surfaceCard,
                          trailing:
                              selected ? const Icon(Icons.check_rounded) : null,
                          onTap: () => Navigator.pop(context, area),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

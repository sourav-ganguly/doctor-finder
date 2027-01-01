import 'package:doctor_finder/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

import '../data/dhaka_areas.dart';

const _allDhaka = 'All Dhaka';

class DhakaAreaPicker extends StatelessWidget {
  static const _iconSize = 22.0;
  static const _gap = 4.0;
  static const _padding = EdgeInsets.symmetric(horizontal: 8);

  final double height;
  final String? selectedArea;
  final ValueChanged<String?> onAreaChanged;

  const DhakaAreaPicker({
    super.key,
    required this.height,
    required this.selectedArea,
    required this.onAreaChanged,
  });

  String get label => selectedArea ?? _allDhaka;

  TextStyle _labelStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge!.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w500,
          );

  double preferredWidth(BuildContext context) {
    final labelWidth = TextPainter.computeWidth(
      text: TextSpan(text: label, style: _labelStyle(context)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    return labelWidth.ceilToDouble() +
        2 * _iconSize +
        _gap +
        _padding.horizontal;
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
          textStyle: _labelStyle(context),
          fixedSize: Size.fromHeight(height),
          tapTargetSize: MaterialTapTargetSize.padded,
          visualDensity: VisualDensity.standard,
          padding: _padding,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on_outlined,
                size: _iconSize, color: OrionColors.shapeBrand),
            const SizedBox(width: _gap),
            Flexible(
                child:
                    Text(label, maxLines: 1, overflow: TextOverflow.ellipsis)),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: _iconSize, color: OrionColors.shapeSecondary),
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

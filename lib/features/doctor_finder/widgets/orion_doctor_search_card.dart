import 'package:doctor_finder/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'dhaka_area_picker.dart';

class OrionDoctorSearchCard extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSearchPressed;
  final String? selectedArea;
  final ValueChanged<String?> onAreaChanged;

  const OrionDoctorSearchCard({
    super.key,
    required this.controller,
    required this.onSearchPressed,
    required this.selectedArea,
    required this.onAreaChanged,
  });

  // Use the compact width even while expanded to avoid switching back and
  // forth when the text fits on one line above the controls.
  bool _needsFullWidth(
    BuildContext context,
    String text,
    TextStyle style,
    double inlineWidth,
  ) {
    if (text.contains('\n')) return true;
    final width = TextPainter.computeWidth(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    return width + 4 > inlineWidth;
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge!;
    const controlSize = 42.0;
    final picker = DhakaAreaPicker(
      height: controlSize,
      selectedArea: selectedArea,
      onAreaChanged: onAreaChanged,
    );
    return Card(
      margin: const EdgeInsets.all(16),
      color: OrionColors.surfaceCard,
      elevation: 1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(30)),
        side: BorderSide(color: OrionColors.litmus100),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 6, 6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            const sendSize = kMinInteractiveDimension;
            final areaWidth = picker.preferredWidth(context);
            final controlsWidth = areaWidth + sendSize + 6;
            final inlineWidth = constraints.maxWidth - controlsWidth;
            return ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, child) {
                final expanded = inlineWidth < 90 ||
                    _needsFullWidth(context, value.text, style, inlineWidth);

                return Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    AnimatedSize(
                      alignment: Alignment.topLeft,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: expanded ? 14 : controlsWidth,
                          bottom: expanded ? sendSize : 0,
                        ),
                        child: child,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: expanded
                                ? constraints.maxWidth - sendSize - 6
                                : areaWidth,
                          ),
                          child: picker,
                        ),
                        const SizedBox(width: 6),
                        IconButton.filled(
                          tooltip: 'Search doctors',
                          icon: const Icon(Icons.arrow_upward_rounded),
                          style: IconButton.styleFrom(
                            fixedSize: const Size.square(controlSize),
                            tapTargetSize: MaterialTapTargetSize.padded,
                            visualDensity: VisualDensity.standard,
                            backgroundColor: OrionColors.surfaceBrand,
                            disabledBackgroundColor: OrionColors.litmus200,
                            foregroundColor: OrionColors.shapeOnBrand,
                            disabledForegroundColor: OrionColors.shapeOnBrand,
                          ),
                          onPressed: value.text.trim().isEmpty
                              ? null
                              : onSearchPressed,
                        ),
                      ],
                    ),
                  ],
                );
              },
              child: Focus(
                canRequestFocus: false,
                onKeyEvent: (_, event) {
                  if (event.logicalKey != LogicalKeyboardKey.enter ||
                      HardwareKeyboard.instance.isShiftPressed ||
                      !controller.value.composing.isCollapsed) {
                    return KeyEventResult.ignored;
                  }
                  if (event is KeyDownEvent &&
                      controller.text.trim().isNotEmpty) {
                    onSearchPressed();
                  }
                  return KeyEventResult.handled;
                },
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 6,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  style: style,
                  cursorColor: OrionColors.surfaceBrand,
                  decoration: InputDecoration(
                    // Keep the field as tall as the buttons on compact desktops.
                    isDense: false,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: InputBorder.none,
                    hintText: inlineWidth >= 90 && inlineWidth < 200
                        ? 'Symptoms…'
                        : 'Describe your symptoms',
                    hintMaxLines: 1,
                    hintStyle:
                        const TextStyle(color: OrionColors.textSubheading),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

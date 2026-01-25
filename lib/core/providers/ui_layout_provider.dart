import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum UiLayout { mobile, desktop }

const double _desktopMinWidth = 800;

final uiLayoutProvider = Provider.family<UiLayout, BuildContext>((ref, context) {
  final width = MediaQuery.sizeOf(context).width;
  return width >= _desktopMinWidth ? UiLayout.desktop : UiLayout.mobile;
});

final isDesktopUiProvider = Provider.family<bool, BuildContext>((ref, context) {
  return ref.watch(uiLayoutProvider(context)) == UiLayout.desktop;
});

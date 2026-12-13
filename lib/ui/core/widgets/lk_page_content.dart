import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class LkPageContent extends StatelessWidget {
  const LkPageContent({
    super.key,
    required this.child,
    this.maxWidth = 820,
    this.padding = const EdgeInsets.fromLTRB(20, 8, 20, 40),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.min(constraints.maxWidth, maxWidth);
        return SingleChildScrollView(
          padding: EdgeInsets.zero,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: width),
              child: Padding(padding: padding, child: child),
            ),
          ),
        );
      },
    );
  }
}

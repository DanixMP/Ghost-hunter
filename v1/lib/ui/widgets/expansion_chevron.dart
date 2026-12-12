import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

class ExpansionChevron extends StatelessWidget {
  const ExpansionChevron({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ExpansibleController.of(context);
    return ListenableBuilder(
      listenable: controller,
      child: const Icon(CupertinoIcons.chevron_down, size: 16),
      builder: (context, icon) => AnimatedRotation(
        turns: controller.isExpanded ? 0.5 : 0,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: icon,
      ),
    );
  }
}

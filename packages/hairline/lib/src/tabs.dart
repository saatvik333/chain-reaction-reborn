import 'package:flutter/widgets.dart';

import 'components.dart';
import 'rules.dart';

/// Exclusive choice among a few named options. Same control as
/// [HairlineSegmented]: one selected tab, no pages hidden behind a bar.
class HairlineTabs extends StatelessWidget {
  const HairlineTabs({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.explicitStates);
    assert(HairlineRules.modeAgnostic);
    return HairlineSegmented(
      options: options,
      selected: selected,
      onSelected: onSelected,
    );
  }
}

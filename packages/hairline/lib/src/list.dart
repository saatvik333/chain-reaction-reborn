import 'package:flutter/widgets.dart';

import 'page.dart';
import 'rules.dart';

/// A ruled Hairline list. Rows stay full width; hairlines sit between them.
/// The host supplies scrolling. Used by settings, info, and any other
/// vertical list of rows.
class HairlineList extends StatelessWidget {
  const HairlineList({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    assert(HairlineRules.stableLayout);
    assert(HairlineRules.modeAgnostic);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: hairlineRuled(children),
    );
  }
}

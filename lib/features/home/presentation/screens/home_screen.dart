import 'package:chain_reaction/features/home/presentation/widgets/home_bottom_bar.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_controls.dart';
import 'package:chain_reaction/features/home/presentation/widgets/home_orb.dart';
import 'package:flutter/material.dart';
import 'package:hairline/hairline.dart';

/// The home screen: one Hairline instrument page. Setup, Continue and Start
/// share one centred column with the orb. The same layout is used for local
/// 2–8 players and for one player versus the computer.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return HairlineInstrumentPage(
      instrument: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: const HairlineColumn(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    HomeOrb(),
                    SizedBox(height: HairlineTokens.pad),
                    HomeControls(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      bottomBar: const HomeBottomBar(),
    );
  }
}

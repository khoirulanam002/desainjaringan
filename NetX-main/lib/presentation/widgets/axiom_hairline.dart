import 'package:flutter/material.dart';
import '../theme/colors.dart';

/// A 1px structural separator line conforming to §4.4.
class AxiomHairline extends StatelessWidget {
  final double topMargin;
  final double bottomMargin;

  const AxiomHairline({
    super.key,
    this.topMargin = 20.0,
    this.bottomMargin = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topMargin, bottom: bottomMargin),
      child: Container(
        height: 1.0,
        color: AxiomColors.hairline,
      ),
    );
  }
}

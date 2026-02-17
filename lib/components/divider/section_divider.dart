import 'package:flutter/material.dart';

class SectionDivider extends StatelessWidget {
  final double height;
  final Color? color;

  const SectionDivider({
    super.key,
    this.height = 8.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: color ?? const Color(0xFFF0F0F0),
    );
  }
}

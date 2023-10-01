import 'package:flutter/material.dart';

import '../../common/const/colors.dart';

class ProgressBar extends StatelessWidget {
  final double current;
  final Color color;

  const ProgressBar({
    Key? key,
    required this.current,
    this.color = PRIMARY_BLUE,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    const gradient = LinearGradient(
      colors: [
        Color(0xffc449f6),
        Color(0xff5613f5),
        // Color(0xff5956ff),
        // Color(0xff0000ff),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    return LayoutBuilder(
      builder: (_, boxConstraints) {
        var x = boxConstraints.maxWidth;
        var percent = (current / 1.0) * x;
        return Stack(
          children: [
            Container(
              width: x,
              height: 13,
              decoration: BoxDecoration(
                color: const Color(0xFF1A1B1C),
                borderRadius: BorderRadius.circular(35),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: percent,
              height: 13,
              decoration: BoxDecoration(
                color: color,
                // gradient: gradient,
                borderRadius: BorderRadius.circular(35),
              ),
            ),
          ],
        );
      },
    );
  }
}
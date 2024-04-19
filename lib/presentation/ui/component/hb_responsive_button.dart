import 'package:flutter/material.dart';

class HbResponsiveButton extends StatelessWidget {
  final VoidCallback onTap;
  final String buttonText;
  final TextStyle buttonTextStyle;
  final double btnSize;
  final BorderRadius? borderRadius;
  final LinearGradient? gradient;
  final Color? color;

  const HbResponsiveButton({
    required this.onTap,
    required this.buttonText,
    required this.buttonTextStyle,
    required this.btnSize,
    this.borderRadius = const BorderRadius.all(Radius.circular(24.0)),
    this.color,
    this.gradient,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: gradient ?? gradient,
          color: color ?? color,
          borderRadius: borderRadius,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: SizedBox(
            width: double.infinity,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: btnSize),
              child: Text(
                buttonText,
                textAlign: TextAlign.center,
                style: buttonTextStyle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

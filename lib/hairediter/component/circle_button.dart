import 'package:flutter/material.dart';

class CircleButton extends StatelessWidget {
  final double buttonSize;
  final Color buttonColor;
  final double iconSize;
  final Color iconColor;
  final IconData icon;
  final String buttonName;
  final Color buttonNameColor;

  const CircleButton({
    required this.buttonSize,
    required this.buttonColor,
    required this.iconSize,
    required this.iconColor,
    required this.icon,
    required this.buttonName,
    required this.buttonNameColor,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: buttonSize,
          height: buttonSize,
          decoration: BoxDecoration(
            color: buttonColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(
              icon,
              color: iconColor,
              size: iconSize,
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        Text(
          buttonName,
          style: TextStyle(
            color: buttonNameColor,
            fontSize: 13.0,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }
}

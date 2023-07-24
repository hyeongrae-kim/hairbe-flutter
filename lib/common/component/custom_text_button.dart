import 'package:flutter/material.dart';

class CustomTextButton extends StatelessWidget {
  final String buttonName;
  final Color buttonColor;
  final Color? rightIconColor;
  final IconData? leftIconData;
  final double? iconSize;
  final double fontSize;
  final Color? iconColor;
  final double width;
  final double height;
  final Color fontColor;
  final bool? offRightDirection;

  const CustomTextButton({
    required this.buttonName,
    required this.buttonColor,
    this.rightIconColor,
    this.leftIconData,
    this.iconSize,
    required this.fontSize,
    this.iconColor,
    required this.width,
    required this.height,
    required this.fontColor,
    this.offRightDirection,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: buttonColor,
        borderRadius: const BorderRadius.all(Radius.circular(22.0)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              leftIconData,
              size: iconSize,
              color: iconColor,
            ),
            Expanded(
              child: Text(
                buttonName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: fontSize,
                  color: fontColor,
                ),
              ),
            ),
            if(offRightDirection!=true)
              Icon(
                Icons.keyboard_arrow_right,
                size: iconSize,
                color: rightIconColor ?? Colors.white,
              ),
            if(offRightDirection==true)
              SizedBox(width: iconSize),
          ],
        ),
      ),
    );
  }
}

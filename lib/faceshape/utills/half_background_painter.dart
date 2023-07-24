import 'package:flutter/material.dart';

class HalfBackgroundPainter extends CustomPainter {
  final String text;
  final BuildContext context;
  final TextStyle textStyle;

  HalfBackgroundPainter({
    required this.text,
    required this.context,
    required this.textStyle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    TextStyle textStyleWithFamily = textStyle.copyWith(fontFamily: 'NotoSans',);

    final Size textSize = _textSize(text, textStyleWithFamily, context);
    final textHeight = textSize.height;

    final paint = Paint();
    paint.color = const Color(0xFFFFF500).withOpacity(0.3); // 배경색

    double i = 0;
    int idx = 0;
    while (i < size.height) {
      Rect halfRect;
      double bgRange = 0;

      while (bgRange < size.width && idx < text.length) {
        Size textSize = _textSize(text[idx], textStyle, context);
        bgRange += textSize.width;
        idx += 1;
        if (bgRange > size.width) {
          if (idx >= text.length) {
            break;
          }
          bgRange -= textSize.width;
          idx -= 1;
          break;
        }
      }
      halfRect = Rect.fromLTWH(0, i + textHeight / 2, bgRange, textHeight / 2);
      i += textHeight;
      canvas.drawRect(halfRect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }

  Size _textSize(String text, TextStyle style, BuildContext context) {
    final TextPainter textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
      textScaleFactor: MediaQuery.of(context).textScaleFactor,
    )..layout(minWidth: 0, maxWidth: double.infinity);
    return textPainter.size;
  }
}

import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';

class ReportParagraph extends StatelessWidget {
  final String? paragraph;
  final double fontSize;
  final FontWeight defaultFontWeight;
  final bool? isMain;

  const ReportParagraph({
    required this.paragraph,
    required this.fontSize,
    required this.defaultFontWeight,
    this.isMain,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if(paragraph==null || paragraph!.isEmpty){
      return Container();
    }
    return  RichText(
      textAlign: isMain==true ? TextAlign.center : TextAlign.start,
      text: TextSpan(
        children: renderParagraph(
          paragraph!,
          fontSize,
          defaultFontWeight,
        ),
      ),
    );
  }

  List<TextSpan> renderParagraph(String paragraph, double fontSize, FontWeight defaultFontWeight) {
    double? fontHeight = fontSize<=15 ? 1.52 : null;
    // double textSpacing = fontSize<=15 ? 0.0 : 0.0; //1.2
    double textSpacing = 0;

    final TextStyle boldColorStyle = TextStyle(
      letterSpacing: textSpacing,
      color: isMain==true ? PRIMARY_RED : PRIMARY_BLUE,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: fontHeight,
      fontFamily: 'NotoSans',
    );
    final TextStyle boldStyle = TextStyle(
      letterSpacing: textSpacing,
      color: isMain==true ? PRIMARY_RED : Colors.black,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: fontHeight,
      fontFamily: 'NotoSans',
    );
    final TextStyle defaultStyle = TextStyle(
      letterSpacing: textSpacing,
      color: Colors.black,
      fontSize: fontSize,
      fontWeight: defaultFontWeight,
      height: fontHeight,
      fontFamily: 'NotoSans',
    );
    List<TextSpan> result = [];

    int idx = 0;
    for (int i = 0; i < paragraph.length - 1; i++) {
      if (paragraph[i] + paragraph[i + 1] == '**') {
        if (idx != i) {
          result.add(
            TextSpan(
              text: paragraph.substring(idx, i),
              style: defaultStyle,
            ),
          );
        }
        int endIdx = paragraph.indexOf('**', i + 2);

        /// database의 구문 에러 발생시 전부다 defaultStyle로 리턴
        if(endIdx==-1){
          result.add(TextSpan(text: paragraph.substring(i+2, paragraph.length), style: defaultStyle,),);
          i = paragraph.length;
          idx = paragraph.length;
          return result;
        }

        result.add(
          TextSpan(
            text: paragraph.substring(i+2, endIdx),
            style: boldStyle,
          ),
        );
        i = endIdx+2;
        idx = i;
      } else if (paragraph[i] + paragraph[i + 1] == '*!') {
        if (idx != i) {
          result.add(
            TextSpan(
              text: paragraph.substring(idx, i),
              style: defaultStyle,
            ),
          );
        }
        int endIdx = paragraph.indexOf('*!', i + 2);

        /// database의 구문 에러 발생시 전부다 defaultStyle로 리턴
        if(endIdx==-1){
          result.add(TextSpan(text: paragraph.substring(i+2, paragraph.length), style: defaultStyle,),);
          i = paragraph.length;
          idx = paragraph.length;
          return result;
        }
        result.add(
          TextSpan(
            text: paragraph.substring(i+2, endIdx),
            style: boldColorStyle,
          ),
        );
        i = endIdx+2;
        idx = i;
      }
    }

    if(idx!=paragraph.length-1){
      result.add(
        TextSpan(
          text: paragraph.substring(idx, paragraph.length),
          style: defaultStyle,
        ),
      );
    }

    return result;
  }
}

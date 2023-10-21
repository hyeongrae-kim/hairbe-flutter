import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/layout/responsive/responsive_center.dart';

class DefaultLayout extends StatelessWidget {
  final Widget child;
  final Widget? bottomNavigationBar;
  final AppBar? appbar;
  final Color? backgroundColor;
  final bool? centerAlign;

  const DefaultLayout({
    Key? key,
    required this.child,
    this.bottomNavigationBar,
    this.appbar,
    this.backgroundColor,
    this.centerAlign,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if(centerAlign==true){
      return Scaffold(
        body: ResponsiveCenter(
          maxContentWidth: BreakPoint.tablet,
          appbar: appbar,
          child: child,
        ),
        bottomNavigationBar: bottomNavigationBar,
        backgroundColor: backgroundColor ?? Colors.white,
      );
    } else{
      return Scaffold(
        appBar: appbar,
        body: child,
        bottomNavigationBar: bottomNavigationBar,
        backgroundColor: backgroundColor ?? Colors.white,
      );
    }
  }
}

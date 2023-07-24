import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/layout/responsive/responsive_center.dart';

class DefaultLayout extends StatelessWidget {
  final Widget child;
  final Widget? bottomNavigationBar;
  final AppBar? appbar;
  final Color? backgroundColor;

  const DefaultLayout({
    Key? key,
    required this.child,
    this.bottomNavigationBar,
    this.appbar,
    this.backgroundColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appbar,
      body: ResponsiveCenter(
        maxContentWidth: BreakPoint.tablet,
        child: child,
      ),
      bottomNavigationBar: bottomNavigationBar,
      backgroundColor: backgroundColor ?? Colors.white,
    );
  }
}

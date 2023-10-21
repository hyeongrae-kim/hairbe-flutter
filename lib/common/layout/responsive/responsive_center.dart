import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';

class ResponsiveCenter extends StatelessWidget {
  final double maxContentWidth;
  final EdgeInsetsGeometry padding;
  final Widget child;
  final AppBar? appbar;

  const ResponsiveCenter({
    Key? key,
    this.maxContentWidth = BreakPoint.tablet,
    this.padding = EdgeInsets.zero,
    this.appbar,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: maxContentWidth,
        child: Padding(
          padding: padding,
          child: appbar == null
              ? child
              : Column(
                  children: [appbar!, child],
                ),
        ),
      ),
    );
  }
}

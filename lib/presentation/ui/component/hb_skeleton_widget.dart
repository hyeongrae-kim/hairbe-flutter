import 'package:flutter/material.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:shimmer/shimmer.dart';

class HbSkeletonWidget extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final bool animate;

  const HbSkeletonWidget({
    this.width = double.infinity,
    this.height = double.infinity,
    this.radius = 0.0,
    required this.animate,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (animate) {
      return Shimmer.fromColors(
        baseColor: HbColor.midGrey,
        highlightColor: HbColor.skeletonGrey,
        period: const Duration(milliseconds: 1000),
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            color: Colors.grey,
          ),
        ),
      );
    } else {
      return Container(
        color: HbColor.skeletonGrey,
        child: Padding(
          padding: width!=double.infinity ? EdgeInsets.zero : const EdgeInsets.all(20.0),
          child: Center(
            child: Image.asset(
              'asset/img/skeleton_logo.webp',
              width: width / 4,
              fit: BoxFit.fitWidth,
            ),
          ),
        ),
      );
    }
  }
}

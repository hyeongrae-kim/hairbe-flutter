import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../const/colors.dart';

class SkeletonWidget extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const SkeletonWidget({
    required this.width,
    required this.height,
    required this.radius,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFDEDFE2),
      highlightColor: Colors.white,
      period: const Duration(milliseconds: 500),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(radius), color: Colors.grey),
      ),
    );
  }
}

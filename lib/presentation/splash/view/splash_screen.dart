import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class SplashScreen extends StatelessWidget {
  static String get routeName => '/splash';

  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const DefaultLayout(
      backgroundColor: PRIMARY_BLUE,
      child: Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}

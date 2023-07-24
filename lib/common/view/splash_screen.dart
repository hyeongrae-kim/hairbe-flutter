import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultLayout(
      child: Container(
        color: PRIMARY_BLUE,
        child: const Center(
          child: Text(
            'HairBe',
            style: TextStyle(
              fontSize: 48.0,
              fontFamily: 'Inder',
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

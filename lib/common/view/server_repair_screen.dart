import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class ServerRepairScreen extends StatelessWidget {
  final String serverMessage;

  const ServerRepairScreen({
    required this.serverMessage,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    return DefaultLayout(
      child: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CircleAvatar(
                backgroundImage: AssetImage('asset/img/coding_cat.gif'),
                radius: 120.0,
              ),
              // Image.asset(
              //   'asset/img/coding_cat.gif',
              // ),
              const SizedBox(height: 24.0),
              SizedBox(
                width: screenW,
                child: const Text(
                  '서버 점검 중 입니다',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
              SizedBox(
                width: screenW,
                child: Text(
                  serverMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

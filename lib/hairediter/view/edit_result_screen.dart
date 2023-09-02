import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class EditResultScreen extends StatelessWidget {
  final Uint8List resultImgFile;

  const EditResultScreen({
    required this.resultImgFile,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultLayout(
      backgroundColor: Colors.yellow,
      appbar: AppBar(),
      child: SafeArea(
        top: true,
        child: Column(
          children: [
            const SizedBox(height: 10.0),
            Image.memory(
              resultImgFile,
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import '../haireditor/provider/hair_editor_provider.dart';

class ImageTest extends ConsumerStatefulWidget {
  const ImageTest({Key? key}) : super(key: key);

  @override
  ConsumerState<ImageTest> createState() => _ImageTestState();
}

class _ImageTestState extends ConsumerState<ImageTest> {
  int img = 1;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final requestFiles = ref.watch(hairEditorRequestFilesProvider);

    if (requestFiles == null) {
      return const DefaultLayout(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    File mask = requestFiles.maskImg;
    File canny = requestFiles.cannyImg;
    File original = requestFiles.originalImg;

    return DefaultLayout(
      appbar: AppBar(),
      child: Column(
        children: [
          const SizedBox(height: 10.0),
          if (img == 1) Image.file(mask),
          if (img == 2) Image.file(canny),
          if (img == 3) Image.file(original),
          const SizedBox(height: 20.0),
          TextButton(
            onPressed: () {
              setState(() {
                img = 1;
              });
            },
            child: const Text('mask'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                img = 2;
              });
            },
            child: const Text('canny'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                img = 3;
              });
            },
            child: const Text('original'),
          ),
        ],
      ),
    );
  }
}

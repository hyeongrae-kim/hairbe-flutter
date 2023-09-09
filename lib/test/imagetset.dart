import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/view/error_screen.dart';

import '../hairediter/model/hair_editer_request_model.dart';
import '../hairediter/provider/hair_editer_provider.dart';

class ImageTest extends ConsumerStatefulWidget {
  const ImageTest({Key? key}) : super(key: key);

  @override
  ConsumerState<ImageTest> createState() => _ImageTestState();
}

class _ImageTestState extends ConsumerState<ImageTest> {
  int img = 1;

  @override
  Widget build(BuildContext context) {
    HairEditerRequestModel? hairEditerRequestModel = ref.watch(hairEditerRequestProvider);

    if(hairEditerRequestModel==null){
      return ErrorScreen(errorText: 'asdf');
    }

    File mask = hairEditerRequestModel.maskImg;
    File canny = hairEditerRequestModel.cannyImg;
    File original = hairEditerRequestModel.originalImg;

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
            child: Text('mask'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                img = 2;
              });
            },
            child: Text('canny'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                img = 3;
              });
            },
            child: Text('original'),
          ),
        ],
      ),
    );
  }
}

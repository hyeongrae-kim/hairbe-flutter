import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/user/user_editor_record_provider.dart';

class EditorRecordLoadingCard extends ConsumerStatefulWidget {
  final EditorRequestModel editorRequestModel;

  const EditorRecordLoadingCard({
    required this.editorRequestModel,
    super.key,
  });

  @override
  ConsumerState<EditorRecordLoadingCard> createState() => _EditorRecordLoadingCardState();
}

class _EditorRecordLoadingCardState extends ConsumerState<EditorRecordLoadingCard> {
  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.sizeOf(context).width;
    return SizedBox(
      width: screenW - 40,
      height: screenW - 40,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: HbRound.borderRadiusXl,
              child: _blurredImage(),
            ),
          ),
          const Center(
            child: Text(
              '생성 중 입니다.',
              style: TextStyle(
                fontSize: 24.0,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blurredImage() {
    String originalImagePath = ref.read(userEditorRecordProvider.notifier).getOriginalImagePath(widget.editorRequestModel.imageName);

    return Stack(
      children: [
        Positioned.fill(
          child: Image.file(
            File(originalImagePath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: HbColor.skeletonGrey,
              );
            },
          ),
        ),
        BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              alignment: Alignment.center,
              color: Colors.black.withOpacity(0.5),
            )),
      ],
    );
  }
}

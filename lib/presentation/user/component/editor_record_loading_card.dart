import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/user/user_editor_record_provider.dart';
import 'package:intl/intl.dart';

class EditorRecordLoadingCard extends ConsumerStatefulWidget {
  final EditorRequestModel editorRequestModel;
  final int index;

  const EditorRecordLoadingCard({
    required this.editorRequestModel,
    required this.index,
    super.key,
  });

  @override
  ConsumerState<EditorRecordLoadingCard> createState() => _EditorRecordLoadingCardState();
}

class _EditorRecordLoadingCardState extends ConsumerState<EditorRecordLoadingCard> {

  @override
  Widget build(BuildContext context) {
    final DateTime createTime = DateTime.parse(widget.editorRequestModel.startTime);
    final String title = 'AI헤어샵 #${widget.index + 1}';
    final String subTitle = DateFormat('yyyy-MM-dd').format(createTime);
    final screenW = MediaQuery.sizeOf(context).width;
    final cardWidth = screenW - 40;
    final cardHeight = screenW - 40;

    return SizedBox(
        width: cardWidth,
        height: cardHeight,
        child: Stack(children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: HbRound.borderRadiusXl,
              child: _blurredImage(cardWidth, cardHeight),
            ),
          ),
          const Center(
              child: Text('사진을 만들고 있어요',
                  style: TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ))),
          Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                  color: Colors.transparent,
                  child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.center, children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3.0),
                            Text(
                              subTitle,
                              style: const TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w300,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 24.0,
                          color: Colors.white,
                        )
                      ]))))
        ]));
  }

  Widget _blurredImage(double cardWidth, double cardHeight) {
    // String originalLocalImagePath = ref.read(userEditorRecordProvider.notifier).getLocalOriginalImagePath(widget.editorRequestModel.imageName);
    return Stack(
      children: [
        // Positioned.fill(
        //   child: Image.file(
        //     File(originalLocalImagePath),
        //     fit: BoxFit.cover,
        //     errorBuilder: (context, error, stackTrace) {
        //       return Container(
        //         color: HbColor.skeletonGrey,
        //       );
        //     },
        //   ),
        // ),
        Positioned.fill(
            child: CachedNetworkImage(
                imageUrl: widget.editorRequestModel.originalImageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) {
                  return HbSkeletonWidget(
                    animate: true,
                    width: cardWidth,
                    height: cardHeight,
                    radius: HbRound.m,
                  );
                },
                errorWidget: (context, url, error) {
                  return Container(
                      width: cardWidth,
                      height: cardHeight,
                      decoration: BoxDecoration(
                        borderRadius: HbRound.borderRadiusM,
                        color: HbColor.midGrey,
                      ),
                      child: const Center(
                          child: Text('Error',
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ))));
                })),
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

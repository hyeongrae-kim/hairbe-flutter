import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_text_only_dialog.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class EditorRecordErrorCard extends StatelessWidget {
  final EditorRequestModel editorRequestModel;
  final int index;

  const EditorRecordErrorCard({
    required this.editorRequestModel,
    required this.index,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final DateTime createTime = DateTime.parse(editorRequestModel.startTime);
    final String title = 'AI헤어샵 #${index + 1}';
    final String subTitle = DateFormat('yyyy-MM-dd').format(createTime);
    final double screenW = MediaQuery.sizeOf(context).width;
    final double cardWidth = screenW - 40;
    final double cardHeight = screenW - 40;

    final bool freeGeneration = editorRequestModel.freeGeneration;

    return SizedBox(
      width: cardWidth,
      height: cardHeight,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: HbRound.borderRadiusXl,
              child: _blurredImage(cardWidth, cardHeight),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('사진 생성 중\n에러가 발생하였습니다.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17.0,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    )),
                const SizedBox(height: 15.0),
                if (freeGeneration)
                  GestureDetector(
                    onTap: () async {
                      final Uri url = Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
                      if (await canLaunchUrl(url)) {
                        launchUrl(
                          url,
                          mode: LaunchMode.externalApplication,
                        );
                      } else {
                        if (context.mounted) {
                          showDialog(
                              context: context,
                              builder: (context) {
                                return const HbTextOnlyDialog(
                                  title: 'ERROR!',
                                  guide: '오픈 카카오톡 링크로 이동 중 에러가 발생했습니다. 카카오톡 ID검색에서 hairbe_official를 추가해보세요! ',
                                  btnText: '확인',
                                );
                              });
                        }
                      }
                    },
                    child: Container(
                      width: cardWidth / 2,
                      padding: EdgeInsets.symmetric(vertical: HbSize.btnS.size),
                      decoration: BoxDecoration(
                        color: HbColor.primaryColor,
                        borderRadius: HbRound.borderRadiusM,
                      ),
                      child: const Center(
                          child: Text('문의하기',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13.0,
                                fontWeight: FontWeight.w500,
                              ))),
                    ),
                  ),
              ],
            ),
          ),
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
                              style: TextStyle(
                                fontSize: 20.0,
                                fontWeight: FontWeight.w700,
                                color: HbColor.midGrey.withOpacity(0.5),
                              ),
                            ),
                            const SizedBox(height: 3.0),
                            Text(
                              subTitle,
                              style: TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w300,
                                color: HbColor.midGrey.withOpacity(0.5),
                              ),
                            ),
                          ],
                        ),
                        Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 24.0,
                          color: HbColor.midGrey.withOpacity(0.5),
                        )
                      ]))))
        ],
      ),
    );
  }

  Widget _blurredImage(double cardWidth, double cardHeight) {
    return Stack(
      children: [
        Positioned.fill(
            child: CachedNetworkImage(
                imageUrl: editorRequestModel.originalImageUrl,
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

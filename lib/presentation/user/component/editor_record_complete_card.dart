import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/user/component/editor_record_delete_dialog.dart';
import 'package:intl/intl.dart';

class EditorRecordCompleteCard extends ConsumerStatefulWidget {
  final int index;
  final EditorRequestModel editorRequestModel;
  final double cardSize;

  const EditorRecordCompleteCard({
    required this.index,
    required this.editorRequestModel,
    required this.cardSize,
    super.key,
  });

  @override
  ConsumerState<EditorRecordCompleteCard> createState() => _EditorRecordCardState();
}

class _EditorRecordCardState extends ConsumerState<EditorRecordCompleteCard> with TickerProviderStateMixin {
  late AnimationController _afterImgController = AnimationController(
    duration: const Duration(seconds: 2),
    vsync: this,
  )..repeat(reverse: true);

  late final Animation<double> _afterImgAnimation = CurvedAnimation(
    parent: _afterImgController,
    curve: Curves.fastOutSlowIn,
  );

  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _afterImgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..addStatusListener((status) async {
        final imageLength = widget.editorRequestModel.editorRequestResultList.length;
        if (status == AnimationStatus.completed) {
          setState(() {
            _currentIndex = (_currentIndex + 1) % imageLength;
          });
          if (_currentIndex % 2 != 0) {
            _afterImgController.duration = const Duration(milliseconds: 2200);
          } else {
            _afterImgController.duration = const Duration(milliseconds: 4200);
          }
          _afterImgController.forward(from: 0.0);
        }
      });
    _afterImgController.forward(from: 0.5);
  }

  @override
  void dispose() {
    _afterImgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime createTime = DateTime.parse(widget.editorRequestModel.startTime);
    final String title = 'AI헤어샵 #${widget.index + 1}';
    final String subTitle = DateFormat('yyyy-MM-dd').format(createTime);
    final List<EditorRequestResultModel> results = widget.editorRequestModel.editorRequestResultList;
    final List<String> imgUrls = results.map((e) => e.imgUrl).toList();

    return SizedBox(
      width: widget.cardSize,
      height: widget.cardSize,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: HbRound.borderRadiusXl,
            child: _imageWidget(imgUrls[_currentIndex % (imgUrls.length)], title, subTitle),
          ),
          FadeTransition(
            opacity: _afterImgAnimation,
            child: _imageWidget(imgUrls[(_currentIndex + 1) % (imgUrls.length)], title, subTitle),
          ),
        ],
      ),
    );
  }

  Widget _imageWidget(String imgUrl, String title, String subTitle) {
    return ClipRRect(
      borderRadius: HbRound.borderRadiusXl,
      child: CachedNetworkImage(
          width: widget.cardSize,
          height: widget.cardSize,
          fit: BoxFit.cover,
          imageUrl: imgUrl,
          errorWidget: (context, url, error) {
            return const HbSkeletonWidget(animate: true);
          },
          placeholder: (context, url) {
            return GestureDetector(
              onTap: () {
                ref.read(editorResultProvider.notifier).fetchDataFromRecord(
                    resultImages: widget.editorRequestModel.editorRequestResultList,
                    imageName: widget.editorRequestModel.imageName,
                    freeGeneration: widget.editorRequestModel.freeGeneration,
                    imageSize: Size(widget.editorRequestModel.imageWidth.toDouble(), widget.editorRequestModel.imageHeight.toDouble()),
                    originImgUrl: widget.editorRequestModel.originalImageUrl);
                context.push(EditorResultScreen.routeName);
              },
              child: const HbSkeletonWidget(animate: true),
            );
          },
          imageBuilder: (context, imageProvider) {
            return GestureDetector(
              onTap: () {
                ref.read(editorResultProvider.notifier).fetchDataFromRecord(
                    resultImages: widget.editorRequestModel.editorRequestResultList,
                    imageName: widget.editorRequestModel.imageName,
                    freeGeneration: widget.editorRequestModel.freeGeneration,
                    imageSize: Size(widget.editorRequestModel.imageWidth.toDouble(), widget.editorRequestModel.imageHeight.toDouble()),
                    originImgUrl: widget.editorRequestModel.originalImageUrl);
                context.push(EditorResultScreen.routeName);
              },
              child: Stack(
                children: [
                  Positioned.fill(child: Image(image: imageProvider, fit: BoxFit.cover)),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: HbRound.borderRadiusXl,
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          HbColor.darkGrey.withOpacity(0.5),
                          Colors.transparent,
                          Colors.transparent,
                          Colors.transparent,
                          Colors.transparent,
                        ],
                      ),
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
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
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                          color: Colors.transparent,
                          child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: GestureDetector(
                                  onTap: () {
                                    _showDeleteDialog();
                                  },
                                  child: Container(
                                      width: 32.0,
                                      height: 32.0,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.black.withOpacity(0.75),
                                      ),
                                      child: const Icon(
                                        Icons.delete,
                                        size: 18.0,
                                        color: Colors.white,
                                      ))))))
                ],
              ),
            );
          }),
    );
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return EditorRecordDeleteDialog(imageName: widget.editorRequestModel.imageName);
      },
    );
  }
}

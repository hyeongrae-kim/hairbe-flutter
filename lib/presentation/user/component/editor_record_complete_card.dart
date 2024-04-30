import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/domain/model/editor_request_model.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_screen.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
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

class _EditorRecordCardState extends ConsumerState<EditorRecordCompleteCard> {

  @override
  Widget build(BuildContext context) {
    final DateTime createTime = DateTime.parse(widget.editorRequestModel.startTime);
    final String title = 'AI헤어샵 #${widget.index + 1}';
    final String subTitle = DateFormat('yyyy-MM-dd').format(createTime);
    // final userEditorRecordState = ref.watch(userImageRecordProvider);

    return GestureDetector(
      onTap: () {
        ref.read(editorResultProvider.notifier).fetchDataFromRecord(
              resultImages: widget.editorRequestModel.editorRequestResultList,
              imageName: widget.editorRequestModel.imageName,
              freeGeneration: widget.editorRequestModel.freeGeneration,
            );
        context.push(EditorResultScreen.routeName);
      },
      child: SizedBox(
        width: widget.cardSize,
        height: widget.cardSize,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: HbRound.borderRadiusXl,
                child: Image.network(
                  widget.editorRequestModel.editorRequestResultList[0].imgUrl,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }
                    return HbSkeletonWidget(
                      animate: true,
                      width: widget.cardSize,
                      height: widget.cardSize,
                      radius: HbRound.m,
                    );
                  },
                ),
              ),
            ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: HbRound.borderRadiusXl,
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.5),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withOpacity(0.5),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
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
                              fontSize: 24.0,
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
              Positioned(
                top: 0,
                right: 0,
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
                        // border: Border.all(color: Colors.white, width: 1.5,),
                      ),
                      child: const Icon(
                        Icons.delete,
                        size: 18.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog() {}
}

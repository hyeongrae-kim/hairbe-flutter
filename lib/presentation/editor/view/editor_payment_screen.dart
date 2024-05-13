import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/faceshape/utills/half_background_painter.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_screen.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';

class EditorPaymentScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor_payment';

  const EditorPaymentScreen({super.key});

  @override
  ConsumerState<EditorPaymentScreen> createState() => _EditorPaymentScreenState();
}

class _EditorPaymentScreenState extends ConsumerState<EditorPaymentScreen> {
  final List<bool> _isExpanded = [true, false, false, false];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(context),
      body: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const Divider(height: 1.0),
              Expanded(
                child: ListView(
                  children: [
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded[0] = !_isExpanded[0];
                        });
                      },
                      child: ListTile(
                        title: Text('선택한 헤어스타일', style: HbTypos.listTileTextStyle),
                        trailing: _isExpanded[0] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    _selectedHairStyle(),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded[1] = !_isExpanded[1];
                        });
                      },
                      child: ListTile(
                        title: Text('내 사진', style: HbTypos.listTileTextStyle),
                        trailing: _isExpanded[1] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    _myPhoto(),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded[2] = !_isExpanded[2];
                        });
                      },
                      child: ListTile(
                        title: Text('상품 안내', style: HbTypos.listTileTextStyle),
                        trailing: _isExpanded[2] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        setState(() {
                          _isExpanded[3] = !_isExpanded[3];
                        });
                      },
                      child: ListTile(
                        title: Text('해지 및 환불안내', style: HbTypos.listTileTextStyle),
                        trailing: _isExpanded[3] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const Divider(height: 3.0, thickness: 3.0, color: Colors.black),
                    const SizedBox(height: 10.0),
                    _goodsCard(),
                    const SizedBox(height: 10.0),
                  ],
                ),
              ),
              _paymentButton(),
              const SizedBox(height: 10.0),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      title: const Text(
        '결제확인',
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: const Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 24.0,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _selectedHairStyle() {
    final EditorState editorState = ref.watch(editorStateProvider);
    List<String> thumbnailUrls = editorState.selectedThumbnailUrl;
    const double thumbnailImageRatio = 3 / 4;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.fastOutSlowIn,
      child: _isExpanded[0]
          ? GridView.builder(
              shrinkWrap: true,
              physics: const ClampingScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 5,
                crossAxisSpacing: 5,
                childAspectRatio: thumbnailImageRatio,
              ),
              itemCount: thumbnailUrls.length,
              itemBuilder: (BuildContext context, int index) {
                return Image.network(
                  thumbnailUrls[index],
                  errorBuilder: (_, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                    );
                  },
                );
              },
            )
          : Container(),
    );
  }

  Widget _myPhoto() {
    String? imagePath = ref.read(editorStateProvider.notifier).getOriginalImagePath();
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.fastOutSlowIn,
      child: _isExpanded[1]
          ? SizedBox(
              width: double.infinity,
              child: ClipRRect(
                borderRadius: HbRound.borderRadiusXl,
                child: imagePath != null
                    ? Image.file(
                        File(imagePath),
                        fit: BoxFit.fitWidth,
                      )
                    : Container(),
              ),
            )
          : Container(),
    );
  }

  Widget _guideGoods() {
    return Container();
  }

  Widget _guideRefund() {
    return Container();
  }

  Widget _goodsCard() {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5.0),
        child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFEC7B4),
              borderRadius: HbRound.borderRadiusXl,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 5.0,
                  spreadRadius: 0.0,
                  offset: const Offset(2, 5),
                ),
              ],
            ),
            child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(children: [
                  SizedBox(
                    width: double.infinity,
                    child: CustomPaint(
                      painter: HalfBackgroundPainter(
                        text: 'AI 헤어 스타일링 10set',
                        context: context,
                        textStyle: const TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF595959),
                        ),
                      ),
                      child: const Text(
                        'AI 헤어 스타일링 10set',
                        style: TextStyle(
                          fontSize: 24.0,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF595959),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40.0),
                  const Row(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(
                      '1500',
                      style: TextStyle(
                        fontSize: 24.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 5.0),
                    Text('won',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                        ))
                  ])
                ]))));
  }

  Widget _paymentButton() {
    return HbResponsiveButton(
      onTap: () async {
        try{
          await ref.read(editorStateProvider.notifier).requestGeneratePaidImage();
        } on Exception catch(e){
          if(mounted) showErrorDialog(context, e.toString());
          return;
        }
        // if (mounted) context.push(EditorResultScreen.routeName);
      },
      buttonText: '헤어스타일 생성하기',
      buttonTextStyle: HbTypos.btnTextStyleL.copyWith(color: Colors.white),
      btnSize: HbSize.btnL.size,
      gradient: LinearGradient(colors: HbColor.primaryGradientColor),
    );
  }
}

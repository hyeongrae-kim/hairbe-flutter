import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/exception/base_exception.dart';
import 'package:hairbe_front/common/exception/custom_payment_exception.dart';
import 'package:hairbe_front/faceshape/utills/half_background_painter.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_screen.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state.dart';
import 'package:hairbe_front/presentation/editor/service/editor_state_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_error_dialog.dart';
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
  bool _paying = false;

  @override
  Widget build(BuildContext context) {
    final double bottomPad = MediaQuery.of(context).padding.bottom;

    return Stack(
      children: [
        Scaffold(
          appBar: _appBar(context),
          body: Container(
            color: HbColor.lightGrey,
            child: ListView(
              physics: const ClampingScrollPhysics(),
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
                  color: Colors.white,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10.0),
                      const Text(
                        '상품 내용',
                        style: TextStyle(
                          fontSize: 20.0,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      _goodsCard(),
                      const SizedBox(height: 25.0),
                    ],
                  ),
                ),
                const SizedBox(height: 10.0),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size, vertical: 10.0),
                  child: const Text(
                    '세부정보 확인',
                    style: TextStyle(
                      fontSize: 20.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded[0] = !_isExpanded[0];
                    });
                  },
                  child: ListTile(
                    title: Text('선택한 헤어스타일', style: HbTypos.listTileTextStyle),
                    trailing: _isExpanded[0] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                    contentPadding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
                  ),
                ),
                _selectedHairStyle(),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded[1] = !_isExpanded[1];
                    });
                  },
                  child: ListTile(
                    title: Text('내 사진', style: HbTypos.listTileTextStyle),
                    trailing: _isExpanded[1] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                    contentPadding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
                  ),
                ),
                _myPhoto(),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded[2] = !_isExpanded[2];
                    });
                  },
                  child: ListTile(
                    title: Text('상품 안내', style: HbTypos.listTileTextStyle),
                    trailing: _isExpanded[2] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                    contentPadding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
                  ),
                ),
                _guideGoods(),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isExpanded[3] = !_isExpanded[3];
                    });
                  },
                  child: ListTile(
                    title: Text('해지 및 환불안내', style: HbTypos.listTileTextStyle),
                    trailing: _isExpanded[3] ? const Icon(Icons.arrow_drop_down) : const Icon(Icons.arrow_left),
                    contentPadding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
                  ),
                ),
                _guideRefund(),
                // const Divider(height: 3.0, thickness: 3.0, color: Colors.black),
                // const SizedBox(height: 10.0),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: bottomPad + 10,
          left: HbSize.screenHorizontalPad.size,
          right: HbSize.screenHorizontalPad.size,
          child: _paymentButton(),
        ),
        if (_paying)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      surfaceTintColor: Colors.white,
      backgroundColor: Colors.white,
      title: const Text(
        '결제확인',
        style: TextStyle(
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
      leading: GestureDetector(
        onTap: () => context.pop(),
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: HbSize.appBarIcon.size,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _selectedHairStyle() {
    final EditorState editorState = ref.watch(editorStateProvider);
    List<String> thumbnailUrls = editorState.selectedThumbnailUrl;
    const double thumbnailImageRatio = 3 / 4;
    final double imageWidth = (MediaQuery.sizeOf(context).width - 40 - 10) / 3;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.fastOutSlowIn,
      child: _isExpanded[0]
          ? GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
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
                return CachedNetworkImage(
                  imageUrl: thumbnailUrls[index],
                  imageBuilder: (context, imageProvider) {
                    return Image(image: imageProvider);
                  },
                  placeholder: (context, url) {
                    return SizedBox.expand(
                        child: Container(
                            color: HbColor.skeletonGrey,
                            child: Padding(
                              padding: EdgeInsets.all(imageWidth / 3),
                              child: Center(
                                  child: Image.asset(
                                'asset/img/skeleton_logo.webp',
                              )),
                            )));
                  },
                  errorWidget: (context, url, error) {
                    return SizedBox.expand(
                        child: Container(
                            color: HbColor.skeletonGrey,
                            child: Padding(
                              padding: EdgeInsets.all(imageWidth / 3),
                              child: Center(
                                  child: Image.asset(
                                'asset/img/skeleton_logo.webp',
                              )),
                            )));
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
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
              child: SizedBox(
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
              ),
            )
          : Container(),
    );
  }

  Widget _guideGoods() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.fastOutSlowIn,
      child: _isExpanded[2]
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  '⋅ 구매 결제 완료 후 즉시 AI 이미지 생성이 시작되고, 생성된 결과물은 헤어비 모바일 앱에서 확인 및 이용할 수 있습니다.'
                  '\n⋅ 생성된 결과물은 1년간 다운로드가 가능하며, 어플내에서 사용자가 결과물을 삭제 시 복원이 불가능합니다.'
                  '\n\n[사업자 정보]'
                  '\n주식회사 베이직파이브'
                  '\n대표이사: 전휘찬'
                  '\n사업자등록번호: 787-86-03205'
                  '\n통신판매업 신고번호: 2024-서울마포-1595'
                  '\n고객센터: hairbeofficial@gmail.com'
                  '\n서울특별시 마포구 마포대로 122, 18층(공덕동, 프론트원)',
                  style: HbTypos.termsTextStyle,
                ),
              ),
            )
          : Container(),
    );
  }

  Widget _guideRefund() {
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.fastOutSlowIn,
      child: _isExpanded[3]
          ? Padding(
              padding: EdgeInsets.symmetric(horizontal: HbSize.screenHorizontalPad.size),
              child: SizedBox(
                width: double.infinity,
                child: Text(
                  '⋅ 본 상품은 회원의 구매 결제 완료 후 즉시 변환이 이루어지는 상품으로, 구매 결제가 완료되면, 전자상거래법 시행령 제 21조(‘소비자의 주문에 따라 개별적으로 생산되는 재화’)에 따라 청약 철회 및 해제(‘청약철회 등’)가 불가합니다.'
                  '\n⋅ 결과물은 AI에 의하여 임의로 생성되므로 회사는 결과물의 품질에 보증할 수 없으며, 이를 이유로 한 환불도 불가능합니다.'
                  '\n⋅ 단, 구매한 상품이 회사가 표시, 광고한 내용과 다르거나 계약내용과 다르게 이행된 경우에는 구매한 날로부터 3개월 이내, 그 사실을 안 날 또는 알 수 있었던 날로부터 30일 이내에 청약철회 등을 할 수 있습니다.'
                  '\n⋅ 또한 회사의 고의 또는 과실로 인해 회원이 구매한 유료서비스를 정상적으로 이용할 수 없는 등 회원에게 피해가 발생할 경우, 회사는 그에 대한 해결을 위해서 최선의 노력을 하며 그와 더불어 해당 피해에 대한 적절한 보상을 합니다.'
                  '\n⋅ 미성년자가 구매하는 경우, 법정대리인이 동의하지 않으면 미성년자 또는 법정대리인이 구매를 취소할 수 있습니다.'
                  '\n⋅ 추가적인 환불에 대한 문의는, hairbeofficial@gmail.com 이메일 또는 카카오톡 플러스친구 아이디 @hairbeofficical을 통해 가능합니다.\n',
                  style: HbTypos.termsTextStyle,
                ),
              ),
            )
          : Container(),
    );
  }

  Widget _goodsCard() {
    return Container(
      decoration: BoxDecoration(
        color: HbColor.primaryColor,
        borderRadius: HbRound.borderRadiusL,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 25.0,
                      height: 25.0,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(
                      width: 15.0,
                      height: 15.0,
                      decoration: BoxDecoration(
                        color: HbColor.primaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 15.0),
                const Text(
                  '헤어 스타일 10종 제공',
                  style: TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const Text(
              '🟡1500',
              style: TextStyle(
                fontSize: 15.0,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentButton() {
    return HbResponsiveButton(
      onTap: () async {
        if (_paying) return;
        setState(() {
          _paying = true;
        });
        try {
          await ref.read(editorStateProvider.notifier).requestGeneratePaidImage();
          setState(() {
            _paying = false;
          });
        } on BaseException catch (e) {
          setState(() {
            _paying = false;
          });
          if (e is CustomPaymentException && e.message == CustomPaymentException.rejectFromUser) return;
          if (mounted) {
            showDialog(context: context, builder: (context) => HbErrorDialog(errorType: e.type, errorText: e.message));
          }
          return;
        }
        if (mounted) context.push(EditorResultScreen.routeName);
      },
      buttonText: '헤어스타일 생성하기',
      buttonTextStyle: HbTypos.btnTextStyleL.copyWith(color: Colors.white),
      btnSize: HbSize.btnL.size,
      gradient: LinearGradient(colors: HbColor.primaryGradientColor),
    );
  }
}

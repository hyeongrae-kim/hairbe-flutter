import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/editor/view/editor_init_screen.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:hairbe_front/presentation/user/component/editor_record_complete_card.dart';
import 'package:hairbe_front/presentation/user/component/editor_record_error_card.dart';
import 'package:hairbe_front/presentation/user/component/editor_record_loading_card.dart';
import 'package:hairbe_front/presentation/user/provider/user_editor_record_state.dart';
import 'package:hairbe_front/presentation/user/provider/user_editor_record_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class UserEditorRecordScreen extends ConsumerStatefulWidget {
  const UserEditorRecordScreen({super.key});

  @override
  ConsumerState<UserEditorRecordScreen> createState() => _UserImageRecordScreenState();
}

class _UserImageRecordScreenState extends ConsumerState<UserEditorRecordScreen> {
  @override
  Widget build(BuildContext context) {
    final imageRecordState = ref.watch(userEditorRecordProvider);

    return switch (imageRecordState) {
      AsyncData(:final value) => _imageRecordView(value),
      AsyncError() => _errorView(),
      _ => _loadingView(),
    };
  }

  Widget _imageRecordView(UserEditorRecordState userEditorRecordState) {
    final screenW = MediaQuery.sizeOf(context).width;
    final editorRequests = userEditorRecordState.editorRequests;

    if(userEditorRecordState.editorRequests.isEmpty){
      return _emptyView();
    }

    return RefreshIndicator(
      color: HbColor.primaryColor,
      strokeWidth: 3.0,
      onRefresh: () async {
        ref.read(userEditorRecordProvider.notifier).reloadData();
      },
      child: ListView.separated(
        itemBuilder: (BuildContext context, int index) {
          bool complete = editorRequests[index].complete;
          bool error = editorRequests[index].hasError;
          if (complete && !error) {
            return Padding(
              padding: index==0 ? const EdgeInsets.only(top: 10.0) : EdgeInsets.zero,
              child: EditorRecordCompleteCard(
                index: index,
                editorRequestModel: editorRequests[index],
                cardSize: screenW - 40,
              ),
            );
          } else if (error){
            return Padding(
              padding: index==0 ? const EdgeInsets.only(top: 10.0) : EdgeInsets.zero,
              child: EditorRecordErrorCard(editorRequestModel: editorRequests[index], index: index),
            );
          } else {
            return Padding(
              padding: index==0 ? const EdgeInsets.only(top: 10.0) : EdgeInsets.zero,
              child: EditorRecordLoadingCard(editorRequestModel: editorRequests[index], index: index),
            );
          }
        },
        separatorBuilder: (BuildContext context, int index) {
          return const SizedBox(height: 10.0);
        },
        itemCount: editorRequests.length,
      ),
    );
  }

  Widget _emptyView(){
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "아직 헤어 생성 기록이 없어요😢\n헤어비의 AI 헤어샵을 통해,\n어울리는 헤어를 찾아보세요!",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 40.0),
          HbResponsiveButton(
            onTap: () {
              context.push(EditorInitScreen.routeName);
            },
            buttonText: '헤어 체험하러 가기',
            buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
            btnSize: HbSize.btnS.size,
            color: HbColor.primaryColor,
            borderRadius: HbRound.borderRadiusM,
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '에러가 발생하였습니다',
            style: TextStyle(
              fontSize: 20.0,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 10.0),
          const Text(
            '사진을 불러오던 중\n서버에서 에러가 발생하였습니다.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 40.0),
          HbResponsiveButton(
            onTap: () async {
              final Uri url = Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
              if (await canLaunchUrl(url)) {
                launchUrl(url, mode: LaunchMode.externalApplication);
              } else{
                /// Todo: error 처리
              }
            },
            buttonText: '카카오톡 문의하기',
            buttonTextStyle: HbTypos.btnTextStyleS.copyWith(color: Colors.white),
            btnSize: HbSize.btnS.size,
            color: HbColor.primaryColor,
            borderRadius: HbRound.borderRadiusM,
          ),
        ],
      ),
    );
  }

  Widget _loadingView() {
    final screenW = MediaQuery.sizeOf(context).width;
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.zero,
      itemBuilder: (BuildContext context, int index) {
        return Padding(
          padding: index==0 ? const EdgeInsets.only(top: 10.0) : EdgeInsets.zero,
          child: HbSkeletonWidget(
            animate: true,
            width: screenW - 40,
            height: screenW - 40,
            radius: HbRound.xl,
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(height: 10.0);
      },
      itemCount: 5,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/domain/model/faceshape/face_shape_report_history_model.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/component/hb_skeleton_widget.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';
import 'package:hairbe_front/presentation/ui/typo/text_styles.dart';
import 'package:hairbe_front/presentation/user/component/report_record_card.dart';
import 'package:hairbe_front/presentation/user/provider/user_report_record_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class UserReportRecordScreen extends ConsumerWidget {
  const UserReportRecordScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportRecordState = ref.watch(userReportRecordProvider);
    return switch (reportRecordState) {
      AsyncData(:final value) => _reportRecordView(value, context, ref),
      AsyncError() => _errorView(),
      _ => _loadingView(),
    };
  }

  Widget _reportRecordView(List<FaceShapeReportHistoryModel> results, BuildContext context, WidgetRef ref) {
    if (results.isEmpty) {
      return _emptyView(context);
    }
    return RefreshIndicator(
      color: HbColor.primaryColor,
      strokeWidth: 3.0,
      onRefresh: () async {
        ref.read(userReportRecordProvider.notifier).reloadData();
      },
      child: ListView.separated(
        itemBuilder: (BuildContext context, int index) {
          return Padding(
            padding: index==0 ? const EdgeInsets.only(top: 10.0) : EdgeInsets.zero,
            child: ReportRecordCard(
              faceShapeReportHistoryModel: results[index],
            ),
          );
        },
        separatorBuilder: (BuildContext context, int index) {
          return const SizedBox(height: 10.0);
        },
        itemCount: results.length,
      ),
    );
  }

  Widget _emptyView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "아직 보고서 생성 기록이 없어요😢\n헤어비의 얼굴형 분석을 통해,\n어울리는 헤어를 찾아보세요!",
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
              /// Todo: 헤어 체험 이동전 카메라 권한 확인
              if(context.mounted) context.push('/camera/$CAMERA_TYPE_REPORT');
              // context.push('/analysis_report');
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

  Widget _loadingView() {
    return ListView.separated(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.zero,
      itemBuilder: (BuildContext context, int index) {
        return HbSkeletonWidget(
          animate: true,
          height: 64,
          radius: HbRound.m,
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(height: 10.0);
      },
      itemCount: 5,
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
              } else {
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
}

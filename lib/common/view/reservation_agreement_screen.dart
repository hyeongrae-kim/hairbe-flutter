import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class ReservationAgreementScreen extends StatelessWidget {
  const ReservationAgreementScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultLayout(
      appbar: renderAppBar(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: ListView(
          children: const [
            Text(
              '1. 개인정보 수집 및 이용안내 동의'
              '\nHairBe는 사전예약 서비스 제공을 위해 다음과 같은 개인정보를 수집하고 있습니다.'
              '\n개인정보 수집을 거부하는 경우 이벤트 참여에 제한이 될 수 있습니다.'
              '\n＊수집하고자 하는 항목: 전화번호'
              '\n＊개인정보 수집 목적: 사전예약 참여, 업데이트 알림 SMS 발송'
              '\n＊보유 및 이용 기간: 사전예약 참여자 DB이용, 헤어 스타일 체험 기능 출시 후 3개월간 보관 후 삭제'
              '\n단 관계법령에 따라 보존이 필요한 경우 해당 기간동안 보관'
              '\n1. 개인정보 제공 및 이용 안내 동의'
              '\nHairBe 사전예약 서비스 제공을 위해 개인 정보를 다음과 같이 제공합니다.'
              '\n＊제공 업체: HairBe 외 별도 제공 업체 없음'
              '\n＊개인정보 제공 목적: 헤어 스타일 체험 서비스 업데이트 알림 안내 SMS 발송',
            )
          ],
        ),
      ),
    );
  }

  AppBar renderAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      title: const Text(
        '개인정보 수집 및 이용약관',
        style: TextStyle(
          color: Colors.black,
          fontSize: 17,
        ),
      ),
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(
          Icons.arrow_back_ios_outlined,
          color: Colors.black,
        ),
      ),
    );
  }
}

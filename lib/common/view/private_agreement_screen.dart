import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class PrivateAgreementScreen extends StatelessWidget {
  const PrivateAgreementScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultLayout(
      appbar: renderAppBar(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: ListView(
          children: const [
            Text('HairBe는 AI 얼굴형 분석 서비스 제공을 위해 개인정보를 수집 및 이용합니다.'
                '\nHairBe는  AI를 활용해 사용자의 얼굴형 분석 레포트를 제공하기 위해서 개인정보를 수집 및 이용합니다.'
                '\n1. 수집하는 개인 정보 항목 : (필수) 이용자 사진'
                '\n2. 수집 및 이용 목적 : AI 얼굴형 분석을 위한 이용자의 얼굴 수치 계산'
                '\n3. 보유 및 이용기간'
                '\n- 이용자가 제공한 사진 : 이용자 삭제 요청시까지 (최대 1년)'
                '\n- 얼굴형 수치분석 결과 사진 : 이용자 삭제 요청시까지 (최대 1년)'
                '\n이용자의 동의는 얼굴형 분석 서비스 종료 시까지 유지되며,  개인정보의 수집 및 이용에 대한 동의를 거부할 수 있습니다.'
                '\n다만, 거부하시는 경우 얼굴형 분석 서비스를 이용할 수 없습니다.'),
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

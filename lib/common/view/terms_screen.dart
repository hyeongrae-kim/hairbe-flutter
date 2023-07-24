import 'package:flutter/material.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultLayout(
      appbar: renderAppBar(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: ListView(
          children: const [
            Text(
              '제1조(목적)'
              '\n이 정책은 HairBe 제공하는 서비스 등의 이용절차, 조건 등 이용자의 서비스 이용과 관련된 당사와 이용자 간의 권리 및 의무, 기타 부수사항을 규정함을 목적으로 합니다.'
              '\n제2조 (정의)'
              '\n‘이용자’라 함은 당사가 제공하는 모든 서비스 내용물(이하 ‘서비스 내용물’이라 함)을 이용하는 자를 말합니다.'
              '\n‘서비스 내용물’이라 함은 당사를 통해 제공되는 모든 내용물을 의미합니다. ‘서비스 내용물’에는 비회원 내용물, HiarBe 내용물이 포함됩니다. ‘비회원 내용물’ 이라 함은 HairBe를 이용하면서 당사 서버에 송신하는 ‘얼굴 사진’, ‘광대의 유무 정보’, ‘턱의 형태 정보’를 의미합니다. ‘HairBe 내용물’ 이라 함은 얼굴형 분석 보고서, 분석 결과 사진, 최근 분석 기록 등 HairBe가 직접 제작하는 모든 내용물을 의미합니다.'
              '\n제3조 (정책의 개정)'
              '\n당사는 법률이나 서비스 변경사항을 반영하기 위한 목적 등으로 이 정책이나 서비스 이용방법, 해당 안내 및 고지사항을 수정할 수 있습니다. 당사가 이 정책을 변경할 경우 당사는 합리적인 방법으로 변경된 내용을 미리 공지합니다.'
              '\n서비스 이용자는 변경된 정책의 적용을 거부할 수 있으나, 이 경우 변경된 정책의 적용을 받는 해당 서비스의 제공은 불가능합니다. 변경된 정책이 시행된 이후에도 계속 당사가 제공하는 서비스를 이용하는 경우 변경된 정책에 동의한 것으로 봅니다.'
              '\n제4조 (저작권)'
              '\n당사를 통해 제공되는 모든 서비스 내용물의 저작권은 당사와 내용물을 제공한 해당 이용자에게 귀속됩니다. 이용자는 당사의 서면 승인 없이 서비스 내용물을 변경,출판 (온라인, 오프라인 포함)  방법에 의하여 이용하게 하여서는 아니 됩니다.',
            ),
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
        '이용약관',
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

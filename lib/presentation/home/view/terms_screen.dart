import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hairbe_front/common/component/default_appbar.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:intl/intl.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String language = Platform.localeName.split('_')[0];
    return DefaultLayout(
      appbar: defaultAppBar(
        context: context,
        title: Intl.message('termsButton'),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: ListView(
          children: [
            language==KOREAN ? koTerms() : enTerms(),
          ],
        ),
      ),
    );
  }

  Widget koTerms() {
    return const Text(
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
    );
  }

  Widget enTerms() {
    return const Text(
      'Article 1 (Purpose)'
      '\nThis policy aims to stipulate the procedures, conditions, and other related matters regarding the use of services provided by HairBe, as well as the rights and obligations between HairBe and datasource users.'
      '\nArticle 2 (Definitions)'
      '\n\'User\' refers to those who use all the contents of services provided by HairBe.'
      '\n\'Service Content\' refers to all content provided through HairBe. This includes \'Non-member Content\' and \'HairBe Content.\' \'Non-member Content\' refers to \'facial photos,\' \'presence of cheekbones information,\' and \'jaw shape information\' sent to HairBe servers while using HairBe. \'HairBe Content\' includes facial shape analysis reports, analysis result photos, recent analysis records, and all content directly produced by HairBe.'
      '\nArticle 3 (Policy Amendment)'
      '\nHairBe may modify this policy, datasource usage methods, relevant guidance, and notifications for the purpose of reflecting changes in the law or datasource. In the event of policy changes, HairBe will provide advance notice of the amended content in a reasonable manner.'
      '\nService users can refuse to apply the changed policy. However, in such cases, the provision of services subject to the changed policy will be impossible. If users continue to use the services provided by HairBe even after the amended policy takes effect, it is considered that they have agreed to the changed policy.'
      '\nArticle 4 (Copyright)'
      '\nThe copyright of all datasource content provided through HairBe belongs to HairBe and the respective user who provided the content. Users are not allowed to modify or use datasource content by any means, including publication (online and offline), without HairBe\'s written consent.',
    );
  }
}

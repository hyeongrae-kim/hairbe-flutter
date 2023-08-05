import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class ReservationScreen extends ConsumerStatefulWidget {
  const ReservationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends ConsumerState<ReservationScreen> {
  String phoneNumber = '';
  bool isChecked = false;
  bool loading = false;

  @override
  void initState() {
    super.initState();

    logScreenView("ReservationScreen");
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    const baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(22.0)),
      borderSide: BorderSide(
        color: Colors.transparent,
        width: 0,
      ),
    );

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: DefaultLayout(
        appbar: renderAppBar(context),
        child: SafeArea(
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Title(),
                const SizedBox(height: 22),
                Expanded(
                  child: ListView(
                    children: [
                      Row(
                        children: [
                          SizedBox(
                            width: (screenW - 54) / 2,
                            child: Image.asset(
                              'asset/img/reservation_sample1.png',
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                          const SizedBox(width: 10.0),
                          SizedBox(
                            width: (screenW - 54) / 2,
                            child: Image.asset(
                              'asset/img/reservation_sample2.png',
                              fit: BoxFit.fitWidth,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () async {
                    logButtonClick('KakaoHairStyleButton');

                    final Uri url = Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
                    if(await canLaunchUrl(url)){
                      launchUrl(url, mode: LaunchMode.externalApplication,);
                    } else{
                      moveErrorPage();
                    }
                  },
                  child: CustomTextButton(
                    buttonName: 'AI 가상헤어 체험하기',
                    buttonColor: PRIMARY_BLUE,
                    fontSize: 17.0,
                    width: screenW,
                    height: 68,
                    fontColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 10.0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AppBar renderAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: false,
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

  moveErrorPage(){
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const ErrorScreen(errorText: '오픈채팅방 연결 과정에서\n에러가 발생했어요.');
        },
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '헤어비의 카카오톡 채널에서,',
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 24,
            color: Color(0xFF6E6E73),
            fontFamily: 'NotoSans',
          ),
        ),
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'AI 가상헤어 기능',
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                  fontFamily: 'NotoSans',
                ),
              ),
              TextSpan(
                text: '을',
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF6E6E73),
                  fontFamily: 'NotoSans',
                ),
              ),
            ],
          ),
        ),
        const Text(
          '미리 체험하세요!',
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 24,
            color: Color(0xFF6E6E73),
            fontFamily: 'NotoSans',
          ),
        ),
      ],
    );
  }
}

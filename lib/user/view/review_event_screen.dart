import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../common/const/colors.dart';

class ReviewEventScreen extends StatefulWidget {
  const ReviewEventScreen({Key? key}) : super(key: key);

  @override
  State<ReviewEventScreen> createState() => _ReviewEventScreenState();
}

class _ReviewEventScreenState extends State<ReviewEventScreen> {
  bool isLoading = true;
  bool isError = false;
  late WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {},
          onPageStarted: (String url) {},
          onPageFinished: (String url) {
            setState(() {
              isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              isError = true;
            });
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('https://www.youtube.com/')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(
        Uri.parse(
            'https://joyous-almandine-6a1.notion.site/78e9ae29ab3a47eda39b55c2903cd2e4?pvs=4'),
      );
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    if (isError) {
      return const ErrorScreen(errorText: '인터넷 서버 에러');
    }

    return DefaultLayout(
      appbar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            context.pop();
          },
          icon: const Icon(
            Icons.chevron_left_rounded,
            size: 32.0,
            color: Colors.black,
          ),
        ),
      ),
      child: SafeArea(
        top: true,
        bottom: false,
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Stack(
                children: [
                  WebViewWidget(
                    controller: controller,
                  ),
                  Positioned(
                    bottom: 32.0,
                    left: 22.0,
                    right: 22.0,
                    child: GestureDetector(
                      onTap: () async {
                        logButtonClick('KakaoFeedbackButton');

                        final Uri url =
                        Uri.parse('https://pf.kakao.com/_eDqxhG/chat');
                        if (await canLaunchUrl(url)) {
                          launchUrl(
                            url,
                            mode: LaunchMode.externalApplication,
                          );
                        } else {
                          moveErrorPage();
                        }
                      },
                      child: CustomTextButton(
                        buttonName: '카톡 채널로 이동하기',
                        buttonColor: PRIMARY_BLUE,
                        fontSize: 17.0,
                        width: screenW,
                        height: 68,
                        fontColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  moveErrorPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return const ErrorScreen(errorText: '오픈채팅방 연결 과정에서\n에러가 발생했어요.');
        },
      ),
    );
  }
}

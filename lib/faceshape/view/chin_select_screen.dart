import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/faceshape/model/face_from_user_model.dart';
import 'package:hairbe_front/faceshape/provider/face_analysis_provider.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/provider/report_provider.dart';
import 'package:hairbe_front/faceshape/view/analysis_report_screen.dart';

class ChinSelectScreen extends ConsumerStatefulWidget {
  const ChinSelectScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ChinSelectScreen> createState() => _ChinSelectScreenState();
}

class _ChinSelectScreenState extends ConsumerState<ChinSelectScreen> {
  List<String> chinTypeNames = ['계란', '둥근', '역삼각', '사각', '육각'];
  List<Chin> chins = [Chin.OVAL, Chin.ROUND, Chin.TRIANGLE, Chin.SQUARE, Chin.DIAMOND];
  List<String> chinImages = [
    'asset/img/egg_chin_',
    'asset/img/circle_chin_',
    'asset/img/triangle_chin_',
    'asset/img/rectangle_chin_',
    'asset/img/diamond_chin_'
  ];
  int selectedIndex = -1;
  @override
  void initState() {
    /// GA log screen
    logScreenView('ChinSelectScreen');

    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    final FaceFromUser status = ref.watch(faceFromUserProvider);
    if(status.chinImageFile==null){
      return const ErrorScreen(errorText: '사진 촬영과정에서\n문제가 생겼습니다.');
    } else if(status.cheek==null){
      return const ErrorScreen(errorText: '광대 선택과정에서\n문제가 생겼습니다.');
    }

    if(status.cheek==true && chinTypeNames.length==5){
      chinTypeNames = chinTypeNames.sublist(2);
      chins = chins.sublist(2);
      chinImages = chinImages.sublist(2);
    } else if(status.cheek==false && chinTypeNames.length==5){
      chinTypeNames = chinTypeNames.where((element) => element!='역삼각').toList();
      chins = chins.where((element) => element!=Chin.TRIANGLE).toList();
      chinImages = chinImages.where((element) => !element.contains('triangle')).toList();
    }

    final File chinImageFile = status.chinImageFile!;
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    return DefaultLayout(
      appbar: renderAppBar(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '본인과 가장 형태가 유사한\n턱을 골라주세요.',
              textAlign: TextAlign.start,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(22.0),
              child: Image.file(File(chinImageFile.path)),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Stack(
                children: [
                  GridView.count(
                    crossAxisCount: 2,
                    // to disable GridView's scrolling
                    shrinkWrap: true,
                    // You won't see infinite size error
                    crossAxisSpacing: 12.0,
                    mainAxisSpacing: 12.0,
                    children: chinTypeNames
                        .asMap()
                        .entries
                        .map((e) => chinBox(e.value, chinImages[e.key], screenW, e.key))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  if (selectedIndex != -1)
                    Positioned(
                      bottom: 24.0,
                      child: GestureDetector(
                        onTap: () {
                          /// Todo delete
                          gaEvent('ReportButton', null);

                          logButtonClick('ReportButton');

                          sendData();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) {
                                return const AnalysisReportScreen(isCreateReport: true);
                              },
                            ),
                          );
                        },
                        child: CustomTextButton(
                          buttonName: '결과 보러가기',
                          buttonColor: PRIMARY_BLUE,
                          iconSize: screenW * 0.06,
                          fontSize: 17,
                          rightIconColor: Colors.white,
                          width: screenW-44,
                          height: 68,
                          fontColor: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void sendData() async {
    int faceAnalysisId = await ref.read(faceAnalysisProvider.notifier).requestFaceAnalysisId();
    if(faceAnalysisId==-1){
      return;
    }
    ref.read(reportProvider.notifier).createReport(faceAnalysisId);
    return;
  }

  AppBar renderAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: false,
      title: const Align(
        alignment: Alignment.centerRight,
        child: Text(
          '3/3',
          style: TextStyle(
            color: Colors.grey,
          ),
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

  Widget chinBox(String chinName, String imgPath, double screenW, int index) {
    String whiteImg = '${imgPath}white.png';
    String blackImg = '${imgPath}black.png';

    return GestureDetector(
      key: UniqueKey(),
      onTap: () {
        ref.read(faceFromUserProvider.notifier).changeChin(chins[index]);
        setState(() {
          selectedIndex = index;
        });
      },
      child: Container(
        width: (screenW - 44) / 2 - 11,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22.0),
          color: selectedIndex == index ? PRIMARY_BLUE : LIGHT_GREY,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              chinName,
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w600,
                color: selectedIndex == index ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 18.0),
            Image.asset(
              selectedIndex == index ? whiteImg : blackImg,
              width: (screenW - 44) / 2 - 33,
            ),
          ],
        ),
      ),
    );
  }
}

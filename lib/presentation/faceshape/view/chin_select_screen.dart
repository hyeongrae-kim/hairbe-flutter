import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utils/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_state.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_analysis_provider.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/presentation/faceshape/provider/report_provider.dart';
import 'package:intl/intl.dart';

import 'package:hairbe_front/common/const/default_values.dart';

class ChinSelectScreen extends ConsumerStatefulWidget {
  final bool hasCheek;
  final String chinName;

  const ChinSelectScreen({required this.hasCheek, required this.chinName, Key? key,}) : super(key: key);

  @override
  ConsumerState<ChinSelectScreen> createState() => _ChinSelectScreenState();
}

class _ChinSelectScreenState extends ConsumerState<ChinSelectScreen> {
  List<String> chinTypeNames = [
    Intl.message('chinTypeOval'),
    Intl.message('chinTypeRound'),
    Intl.message('chinTypeDiamond'),
    Intl.message('chinTypeSquare'),
    Intl.message('chinTypeTriangle'),
  ];
  List<Chin> chins = [Chin.OVAL, Chin.ROUND, Chin.DIAMOND, Chin.SQUARE, Chin.TRIANGLE];
  List<String> chinImages = [
    'asset/img/egg_chin_',
    'asset/img/circle_chin_',
    'asset/img/diamond_chin_',
    'asset/img/rectangle_chin_',
    'asset/img/triangle_chin_',
  ];
  int selectedIndex = -1;



  @override
  void initState() {
    /// GA log screen
    super.initState();
    logScreenView('ChinSelectScreen');

    int tmp = 0;
    for(int i=0; i<5; i++){
      if(Chin.values[i].name==widget.chinName){
        tmp=i;
      }
    }
    if(widget.hasCheek && (tmp==0 || tmp==1)){
      setState(() {
        selectedIndex=-1;
      });
    } else if(!widget.hasCheek &&(tmp==4)){
      setState(() {
        selectedIndex=-1;
      });
    } else if(widget.hasCheek){
      setState(() {
        selectedIndex=tmp-2;
      });
    } else{
      setState(() {
        selectedIndex = tmp;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final FaceFromUser status = ref.watch(faceFromUserProvider);
    if (status.chinImageFile == null) {
      return ErrorScreen(errorText: Intl.message('errorMsgTakePhoto'));
    } else if (status.cheek == null) {
      return ErrorScreen(errorText: Intl.message('errorMsgCheekSelect'));
    }

    if (status.cheek == true && chinTypeNames.length == 5) {
      chinTypeNames = chinTypeNames.sublist(2);
      chins = chins.sublist(2);
      chinImages = chinImages.sublist(2);
    } else if (status.cheek == false && chinTypeNames.length == 5) {
      chinTypeNames = chinTypeNames.where((element) => element != Intl.message('chinTypeTriangle')).toList();
      chins = chins.where((element) => element != Chin.TRIANGLE).toList();
      chinImages = chinImages.where((element) => !element.contains('triangle')).toList();
    }

    final File chinImageFile = status.chinImageFile!;
    // final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;
    final screenW = MediaQuery.of(context).size.width;

    return DefaultLayout(
      appbar: renderAppBar(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Intl.message('chinQuestion'),
              textAlign: TextAlign.start,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 24,
              ),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(22.0),
              child: Image.file(
                File(chinImageFile.path),
                width: screenW,
                fit: BoxFit.fitWidth,
              ),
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
                    children: chinTypeNames.asMap().entries.map((e) => chinBox(e.value, chinImages[e.key], screenW, e.key)).toList(),
                  ),
                  const SizedBox(height: 12),
                  if (selectedIndex != -1)
                    Positioned(
                      bottom: 36.0,
                      child: GestureDetector(
                        onTap: () {
                          logButtonClick('ReportButton');
                          sendData();
                          context.push(Uri(path: '/analysis_report', queryParameters: {'report_type': REPORT_TYPE_INIT}).toString());
                        },
                        child: CustomTextButton(
                          buttonName: Intl.message('getReportButton'),
                          buttonColor: PRIMARY_BLUE,
                          iconSize: screenW * 0.06,
                          fontSize: 17,
                          rightIconColor: Colors.white,
                          width: screenW - 44,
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
    if (faceAnalysisId == -1) {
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
          context.pop();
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

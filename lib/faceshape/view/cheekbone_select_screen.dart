import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/layout/responsive/breakpoint.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/view/chin_select_screen.dart';

class CheekboneSelectScreen extends ConsumerStatefulWidget {
  const CheekboneSelectScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CheekboneSelectScreen> createState() =>
      _CheekboneSelectScreenState();
}

class _CheekboneSelectScreenState extends ConsumerState<CheekboneSelectScreen> {
  @override
  void initState() {
    /// GA log screen
    logScreenView('CheekboneSelectScreen');
    super.initState();
  }


  @override
  Widget build(BuildContext context) {
    File cheekImageFile = ref.read(faceFromUserProvider).cheekImageFile!;
    final screenW = MediaQuery.of(context).size.width > BreakPoint.tablet ? BreakPoint.tablet : MediaQuery.of(context).size.width;

    return DefaultLayout(
      appbar: renderAppBar(),
      backgroundColor: Colors.white,
      child: SafeArea(
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    const Text(
                      '평소 광대가 부각된 편이라\n생각하시나요?',
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22.0),
                      child: Image.file(cheekImageFile,),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: (){
                      ref.read(faceFromUserProvider.notifier).changeCheek(false);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return const ChinSelectScreen();
                          },
                        ),
                      );
                    },
                    child: renderButton(screenW, '아니오', Icons.close_rounded, PRIMARY_RED),
                  ),
                  const SizedBox(width: 22.0),
                  GestureDetector(
                    onTap: (){
                      ref.read(faceFromUserProvider.notifier).changeCheek(true);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return const ChinSelectScreen();
                          },
                        ),
                      );
                    },
                    child: renderButton(screenW, '예', Icons.check_rounded, PRIMARY_BLUE),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget renderButton(double screenW, String text, IconData iconData, Color color) {
    return Container(
      width: (screenW - 66) / 2,
      height: 68,
      decoration: BoxDecoration(
        color: LIGHT_GREY,
        borderRadius: BorderRadius.circular(22.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Icon(
            iconData,
            color: color,
            size: 25,
          ),
          Text(
            text,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  AppBar renderAppBar() {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: false,
      title: const Align(
        alignment: Alignment.centerRight,
        child: Text(
          '2/3',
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
}

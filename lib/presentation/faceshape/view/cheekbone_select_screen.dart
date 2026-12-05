import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utils/ga_log_event.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_provider.dart';
import 'package:intl/intl.dart';

import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/presentation/faceshape/provider/face_from_user_state.dart';

class CheekboneSelectScreen extends ConsumerStatefulWidget {
  const CheekboneSelectScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CheekboneSelectScreen> createState() => _CheekboneSelectScreenState();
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
    final screenW = MediaQuery.of(context).size.width;
    final bool? hasCheek = ref.watch(faceFromUserProvider).cheek;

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
                    Text(
                      Intl.message('cheekboneQuestion'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 24,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(22.0),
                      child: Image.file(
                        cheekImageFile,
                        width: screenW,
                        fit: BoxFit.fitWidth,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            ref.read(faceFromUserProvider.notifier).changeCheek(false);
                          },
                          child: renderButton(
                            screenW,
                            Intl.message('noButton'),
                            hasCheek == false ? PRIMARY_BLUE : LIGHT_GREY,
                            hasCheek == false ? Colors.white : Colors.black,
                          ),
                        ),
                        const SizedBox(width: 10.0),
                        GestureDetector(
                          onTap: () {
                            ref.read(faceFromUserProvider.notifier).changeCheek(true);
                          },
                          child: renderButton(
                            screenW,
                            Intl.message('yesButton'),
                            hasCheek == true ? PRIMARY_BLUE : LIGHT_GREY,
                            hasCheek == true ? Colors.white : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: GestureDetector(
                  onTap: () {
                    final bool? chinValue = ref.read(faceFromUserProvider).cheek;
                    final Chin? chin = ref.read(faceFromUserProvider).chin;
                    if (chinValue == null || chin==null) {
                      return;
                    }
                    context.push(Uri(path: '/chin', queryParameters: {'cheek': chinValue.toString(), 'chinName': chin.name}).toString());
                  },
                  child: CustomTextButton(
                    buttonName: Intl.message('nextButton'),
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
      ),
    );
  }

  Widget renderButton(double screenW, String text, Color buttonColor, Color textColor) {
    return Container(
      width: (screenW - 54) / 2,
      height: 68,
      decoration: BoxDecoration(
        color: buttonColor,
        borderRadius: BorderRadius.circular(24.0),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: 17,
              fontWeight: FontWeight.w500,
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
          context.pop();
        },
        icon: const Icon(
          Icons.arrow_back_ios_outlined,
          color: Colors.black,
        ),
      ),
    );
  }
}

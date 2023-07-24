import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/faceshape/model/face_from_user_model.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/view/before_shoot_screen.dart';

class SelectGenderScreen extends ConsumerWidget {
  const SelectGenderScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageWidth = MediaQuery.of(context).size.width;
    final pageHeight = MediaQuery.of(context).size.width;

    // SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom]);

    return DefaultLayout(
      appbar: renderAppBar(context),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        children: [
          const Text(
            '성별을 선택해주세요.',
            style: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                children: [
                  genderBox(true, pageWidth, pageHeight, ref, context),
                  Container(
                    width: (pageWidth - 66) / 2,
                    height: 240,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(22.0),
                    ),
                    child: const Center(
                        child: Text(
                      '준비중입니다!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17.0,
                        fontWeight: FontWeight.w400,
                      ),
                    )),
                  ),
                ],
              ),
              const SizedBox(width: 22),
              genderBox(false, pageWidth, pageHeight, ref, context),
            ],
          ),
        ],
      ),
    );
  }

  Widget genderBox(bool isMale, double pageWidth, double pageHeight, WidgetRef ref, BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (isMale) {
          return;
        }
        Gender gender = isMale ? Gender.male : Gender.female;
        ref.read(faceFromUserProvider.notifier).changeGender(gender);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) {
              return const BeforeShootScreen();
            },
          ),
        );
      },
      child: Container(
        width: (pageWidth - 66) / 2,
        height: 240,
        decoration: BoxDecoration(
          color: LIGHT_GREY,
          borderRadius: BorderRadius.circular(22.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              isMale ? Icons.male : Icons.female,
              size: 80.0,
            ),
            Text(
              isMale ? '남자' : '여자',
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 17,
              ),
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
      centerTitle: false,
      title: const Align(
        alignment: Alignment.centerRight,
        child: Text(
          '1/4',
          style: TextStyle(
            color: Colors.grey,
            fontSize: 17,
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

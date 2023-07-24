import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/faceshape/provider/face_from_user_provider.dart';
import 'package:hairbe_front/faceshape/view/before_shoot_screen.dart';

class InputNameScreen extends ConsumerStatefulWidget {
  const InputNameScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<InputNameScreen> createState() => _InputNameScreenState();
}

class _InputNameScreenState extends ConsumerState<InputNameScreen> {
  String username = '';

  @override
  Widget build(BuildContext context) {
    final pageWidth = MediaQuery.of(context).size.width;
    final pageIconSize = pageWidth * 0.06;

    const baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(22.0)),
      borderSide: BorderSide(
        color: Colors.transparent,
        width: 0,
      ),
    );

    return GestureDetector(
      onTap: (){
        FocusScope.of(context).unfocus();
      },
      child: DefaultLayout(
        appbar: renderAppBar(),
        backgroundColor: Colors.white,
        child: SafeArea(
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '이름을 입력해주세요.',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 22),
                TextFormField(
                  maxLength: 6,
                  onChanged: (String value) {
                    setState(() {
                      username = value;
                    });
                  },
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.all(20),
                    fillColor: LIGHT_GREY,
                    filled: true,
                    focusedBorder: baseBorder.copyWith(
                      borderSide: baseBorder.borderSide.copyWith(
                        color: PRIMARY_BLUE,
                        width: 2.0,
                      ),
                    ),
                    border: baseBorder,
                    enabledBorder: baseBorder,
                  ),
                ),
                Expanded(child: Container()),
                if(username.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: GestureDetector(
                      onTap: (){
                        FocusScope.of(context).unfocus();
                        ref.read(faceFromUserProvider.notifier).changeUserName(username);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) {
                              return const BeforeShootScreen();
                            },
                          ),
                        );
                      },
                      child: CustomTextButton(
                        buttonName: '다음',
                        buttonColor: PRIMARY_BLUE,
                        iconSize: pageIconSize,
                        fontSize: 17,
                        iconColor: Colors.white,
                        width: pageWidth,
                        height: 68,
                        fontColor: Colors.white,
                      ),
                    ),
                  ),
                ],
            ),
          ),
        ),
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
          '2/5',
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

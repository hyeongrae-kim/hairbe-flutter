import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/private_agreement_screen.dart';
import 'package:hairbe_front/common/view/root_tab.dart';
import 'package:hairbe_front/user/model/user_create_model.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';

class InitAgreeDialog extends ConsumerStatefulWidget {
  const InitAgreeDialog({Key? key}) : super(key: key);

  @override
  ConsumerState<InitAgreeDialog> createState() => _InitAgreeDialogState();
}

class _InitAgreeDialogState extends ConsumerState<InitAgreeDialog> {
  bool allCheck = false;
  bool essentialCheck = false;
  bool selectCheck = false;

  @override
  Widget build(BuildContext context) {
    if (!essentialCheck || !selectCheck) {
      setState(() {
        allCheck = false;
      });
    }
    return Scaffold(
      backgroundColor: PRIMARY_BLUE.withOpacity(0.5),
      body: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.0),
        ),
        child: SizedBox(
          height: 285.0,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 26.0),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22.0),
                  child: Column(
                    children: [
                      totalCheck(),
                      const SizedBox(height: 10.0),
                      const Divider(
                        color: DARK_GREY,
                        height: 1.0,
                      ),
                      const SizedBox(height: 10.0),
                      secondCheck(),
                      const SizedBox(height: 10.0),
                      thirdCheck(),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (!essentialCheck) {
                    return;
                  }

                  PrivacyPolicyAgreementRequestModel policy =
                      PrivacyPolicyAgreementRequestModel(
                    advertisementConsent: selectCheck,
                    privacyPolicyConsent: essentialCheck,
                  );
                  UserCreateModel userCreateParams = UserCreateModel(
                    deviceInfoRequest: DeviceInfoRequestModel(
                      registrationToken: '',
                    ),
                    privacyPolicyAgreementRequest: policy,
                  );

                  ref
                      .read(userCreateParamsProvider.notifier)
                      .update((state) => userCreateParams);
                  await ref.read(userProvider.notifier).getUserName();
                  if(essentialCheck){
                    logFirstUser('InitUserEssentialCheck');
                  }
                  if(selectCheck){
                    logFirstUser('InitUserSelectCheck');
                  }
                  logFirstUser('InitUserEnterService');
                  moveRootTab();
                },
                child: Container(
                  height: 54,
                  decoration: BoxDecoration(
                    color: essentialCheck ? PRIMARY_BLUE : LIGHT_GREY,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(22.0),
                      bottomRight: Radius.circular(22.0),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '확인',
                      style: TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.w400,
                        color: essentialCheck ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void moveRootTab() {
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const RootTab(isForceUpdate: null,),
      ),
      (route) => false,
    );
    // Navigator.of(context).pop();
  }

  Widget totalCheck() {
    return GestureDetector(
      onTap: () {
        setState(() {
          allCheck = !allCheck;
          essentialCheck = allCheck ? true : false;
          selectCheck = allCheck ? true : false;
        });
      },
      child: Row(
        children: [
          circleCheck(UniqueKey(), 28.0, allCheck),
          const SizedBox(width: 10.0),
          const Expanded(
            child: Text(
              '모두 동의합니다.',
              textAlign: TextAlign.start,
              style: TextStyle(
                fontSize: 17.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget secondCheck() {
    return SizedBox(
      height: 30.0,
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  essentialCheck = !essentialCheck;
                });
              },
              child: Row(
                children: [
                  circleCheck(UniqueKey(), 25.0, essentialCheck),
                  const SizedBox(width: 10.0),
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: '[필수] ',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w700,
                            color: Colors.red,
                            fontFamily: 'NotoSans',
                          ),
                        ),
                        TextSpan(
                          text: '개인정보 수집 및 허용',
                          style: TextStyle(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                            fontFamily: 'NotoSans',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PrivateAgreementScreen(),
                ),
              );
            },
            child: const Icon(
              Icons.keyboard_arrow_right,
              size: 20.0,
              color: DARK_GREY,
            ),
          ),
        ],
      ),
    );
  }

  Widget thirdCheck() {
    return SizedBox(
      height: 30.0,
      child: Row(
        children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    selectCheck = !selectCheck;
                  });
                },
                child: Row(
                  children: [
                    circleCheck(UniqueKey(), 25.0, selectCheck),
                    const SizedBox(width: 10.0),
                    const Text(
                      '[선택] 마케팅 푸시알림 동의',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w400,
                        fontFamily: 'NotoSans',
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget circleCheck(UniqueKey key, double size, bool isChecked) {
    return Container(
      key: key,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isChecked ? PRIMARY_BLUE : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          width: 1,
          color: isChecked ? Colors.white : DARK_GREY,
        ),
      ),
      child: Icon(
        Icons.check,
        color: isChecked ? Colors.white : DARK_GREY,
        size: 15,
      ),
    );
  }
}

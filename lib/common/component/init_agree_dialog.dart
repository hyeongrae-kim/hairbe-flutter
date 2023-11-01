import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/user/model/user_create_model.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../const/default_values.dart';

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
    final double screenW = MediaQuery.of(context).size.width;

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
          width: screenW > DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW,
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
                  SharedPreferences? pref = await ref.read(prefProvider);
                  if (pref == null) {
                    /// todo shared pref error state
                    return;
                  }
                  final String language = pref.getString(LANGUAGE_CODE_KEY) ?? ENGLISH;

                  PrivacyPolicyAgreementRequestModel policy = PrivacyPolicyAgreementRequestModel(
                    advertisementConsent: selectCheck,
                    privacyPolicyConsent: essentialCheck,
                  );
                  UserCreateModel userCreateParams = UserCreateModel(
                    deviceInfoRequest: DeviceInfoRequestModel(
                      registrationToken: '',
                    ),
                    privacyPolicyAgreementRequest: policy,
                    language: language.toUpperCase(),
                  );

                  ref.read(userCreateParamsProvider.notifier).update((state) => userCreateParams);
                  await ref.read(userProvider.notifier).getUserName();
                  if (essentialCheck) {
                    logFirstUser('InitUserEssentialCheck');
                  }
                  if (selectCheck) {
                    logFirstUser('InitUserSelectCheck');
                  }
                  logFirstUser('InitUserEnterService');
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
                      Intl.message('confirmButton'),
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
          Expanded(
            child: Text(
              Intl.message('agreementAllCheck'),
              textAlign: TextAlign.start,
              style: const TextStyle(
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
    return Row(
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
                Text(
                  Intl.message('privateAgreementTitle'),
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w400,
                    fontFamily: 'NotoSans',
                  ),
                ),
              ],
            ),
          ),
        ),
        GestureDetector(
          onTap: () async {
            try {
              SharedPreferences? pref = await ref.read(prefProvider);
              if (pref == null) {
                /// todo shared pref error state
                return;
              }
              final String language = pref.getString(LANGUAGE_CODE_KEY) ?? ENGLISH;
              final Uri url = language == KOREAN
                  ? Uri.parse('https://hairbe-privacyagreement.oopy.io/')
                  : Uri.parse('https://joyous-almandine-6a1.notion.site/HairBe-Privacy-Policy-ea15432043234b038588897b791e32b6?pvs=4');
              launchUrl(url);
            } catch (e) {
              context.push(Uri(path: '/error', queryParameters: {'error_text': Intl.message('errorMsgPrivacy')}).toString());
            }
          },
          child: const Icon(
            Icons.keyboard_arrow_right,
            size: 20.0,
            color: DARK_GREY,
          ),
        ),
      ],
    );
  }

  Widget thirdCheck() {
    return Row(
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
                Flexible(
                  child: Text(
                    Intl.message('marketingAgreementTitle'),
                    textAlign: TextAlign.start,
                    style: const TextStyle(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'NotoSans',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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

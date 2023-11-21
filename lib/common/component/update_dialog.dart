import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/provider/remote_config_provider.dart';
import 'package:intl/intl.dart';
import 'package:store_redirect/store_redirect.dart';

void showUpdateDialog(BuildContext context, bool isForce) {
  final double screenW = MediaQuery.of(context).size.width;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return WillPopScope(
        onWillPop: () async => false,
        child: Consumer(builder: (context, ref, _) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: SizedBox(
              width: screenW > DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW,
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.only(top: 48.0, bottom: 10.0, left: 12.0, right: 12.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              isForce ? Intl.message('minUpdateDialogDesc') : Intl.message('latestUpdateDialogDesc'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15.0,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48.0),
                      GestureDetector(
                        onTap: () {
                          StoreRedirect.redirect(
                            androidAppId: 'com.atowner.hairbe',
                            iOSAppId: '6452395655',
                          );
                        },
                        child: CustomTextButton(
                          buttonName: Intl.message('getUpdateButton'),
                          buttonColor: PRIMARY_BLUE,
                          fontSize: 15.0,
                          width: screenW > DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW,
                          height: 58.0,
                          fontColor: Colors.white,
                        ),
                      ),
                      if (!isForce)
                        TextButton(
                          onPressed: () {
                            context.pop();
                            ref.read(remoteConfigProvider.notifier).setUpdateState(null);
                          },
                          child: Text(Intl.message('updateLaterButton')),
                        ),
                      if(isForce)
                        const SizedBox(height: 14.0),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      );
    },
  );
}
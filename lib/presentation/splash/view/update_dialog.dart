import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/splash/view/init_agree_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/presentation/splash/provider/splash_state.dart';
import 'package:hairbe_front/presentation/splash/provider/update_state.dart';
import 'package:hairbe_front/presentation/user/provider/user_state.dart';
import 'package:hairbe_front/presentation/splash/provider/splash_provider.dart';
import 'package:hairbe_front/presentation/user/provider/user_provider.dart';
import 'package:intl/intl.dart';
import 'package:store_redirect/store_redirect.dart';

class UpdateDialog extends ConsumerWidget {
  static String get routeName => '/update_dialog';

  const UpdateDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SplashState splashState = ref.read(splashProvider).requireValue;
    final UserState userState = ref.read(userProvider).requireValue;
    final double screenW = MediaQuery.sizeOf(context).width;

    splashState as HaveNewVersion;

    return Scaffold(
      backgroundColor: PRIMARY_BLUE.withOpacity(0.5),
      body: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: IntrinsicHeight(
            child: Padding(
          padding: const EdgeInsets.only(top: 20.0, bottom: 10.0, left: 16.0, right: 16.0),
          child: SizedBox(
            width: screenW > DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        splashState.updateState == UpdateState.forceUpdate
                            ? Intl.message('minUpdateDialogDesc')
                            : Intl.message('latestUpdateDialogDesc'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        splashState.updateMsg,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20.0),
                GestureDetector(
                  onTap: () {
                    StoreRedirect.redirect(
                      androidAppId: 'com.atowner.hairbe',
                      iOSAppId: '6452395655',
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12.0,
                    ),
                    decoration: BoxDecoration(
                      color: PRIMARY_BLUE,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Center(
                      child: Text(
                        Intl.message('getUpdateButton'),
                        style: const TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
                if(splashState.updateState ==UpdateState.forceUpdate)
                  const SizedBox(height: 12.0),
                if (splashState.updateState == UpdateState.optionalUpdate)
                  TextButton(
                    onPressed: () {
                      if(userState is UserExist){
                        context.go('/');
                      } else{
                        context.go(InitAgreeDialog.routeName);
                      }
                    },
                    child: Text(
                      Intl.message('updateLaterButton'),
                      style: const TextStyle(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        )),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/user/provider/user_reservatioin_provider.dart';

import '../../common/const/colors.dart';

class ReservationCompleteScreen extends ConsumerWidget {
  const ReservationCompleteScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(userReservationProvider);

    if(data is ModelLoading){
      return const DefaultLayout(
        child: Center(child: CircularProgressIndicator(),),
      );
    } else if(data is ModelError){
      return ErrorScreen(errorText: data.message);
    }

    logScreenView('ReservationCompleteScreen');
    return DefaultLayout(
      appbar: renderAppBar(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              /// src : "https://kr.freepik.com/free-vector/party-popper_35202596.htm#query=%EA%B9%9C%EC%A7%9D%ED%8C%8C%ED%8B%B0%20%EC%9D%B4%EB%AA%A8%ED%8B%B0%EC%BD%98&position=6&from_view=search&track=ais"
              /// juciy_fish, freepick
              'asset/img/completion.png',
              width: 250,
              fit: BoxFit.fitWidth,
            ),
            const Text(
              '참여해주셔서 감사합니다!',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 24.0,
              ),
            ),
            const SizedBox(height: 10.0),
            const Text(
              '서비스 업데이트시 SMS를 통해 알림이 전송됩니다.',
              style: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 15.0,
                color: DARK_GREY,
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
      leading: IconButton(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(
          Icons.close_rounded,
          color: Colors.black,
        ),
      ),
    );
  }
}

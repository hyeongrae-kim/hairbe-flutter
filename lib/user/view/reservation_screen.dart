import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/custom_text_button.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/utills/ga_log_event.dart';
import 'package:hairbe_front/common/view/reservation_agreement_screen.dart';
import 'package:hairbe_front/user/provider/user_reservatioin_provider.dart';
import 'package:hairbe_front/user/view/reservation_complete_screen.dart';

class ReservationScreen extends ConsumerStatefulWidget {
  const ReservationScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends ConsumerState<ReservationScreen>
    with SingleTickerProviderStateMixin {
  String phoneNumber = '';
  bool isChecked = false;
  bool loading = false;

  late AnimationController _controller;
  late Animation<double> _animation;
  late Animation<double> _animation2;

  @override
  void initState() {
    super.initState();

    logScreenView("ReservationScreen");

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _animation = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(_controller);


    _animation.addStatusListener((status) {
      if(status == AnimationStatus.completed){
        _controller.reverse();
      } else if(status == AnimationStatus.dismissed){
        _controller.forward();
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;

    const baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(22.0)),
      borderSide: BorderSide(
        color: Colors.transparent,
        width: 0,
      ),
    );

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: DefaultLayout(
        appbar: renderAppBar(context),
        child: SafeArea(
          bottom: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Title(),
                const SizedBox(height: 22),
                TextFormField(
                  keyboardType: TextInputType.phone,
                  maxLength: 11,
                  onChanged: (String value) {
                    setState(() {
                      phoneNumber = value;
                    });
                  },
                  decoration: InputDecoration(
                    counterText: '',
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
                const SizedBox(height: 10.0),
                agreementCheck(),
                const SizedBox(height: 10.0),
                Expanded(
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16.0,),
                        child: Image.asset(
                          'asset/img/service_before.png',
                          fit: BoxFit.fitWidth,
                        ),
                      ),
                      FadeTransition(
                        opacity: _animation,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16.0,),
                          child: Image.asset(
                            'asset/img/service_after.png',
                            fit: BoxFit.fitWidth,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10.0),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GestureDetector(
                    onTap: () async {
                      if (phoneNumber.length < 5 || !isChecked || loading) {
                        return;
                      }
                      setState(() {
                        loading = true;
                      });
                      FocusScope.of(context).unfocus();
                      await ref
                          .read(userReservationProvider.notifier)
                          .sendPhoneNumber(phoneNumber);
                      setState(() {
                        loading = false;
                      });
                      logButtonClick('ReservationButton');

                      /// Todo delete
                      gaEvent('ReservationButton', null);
                      movePage();
                    },
                    child: CustomTextButton(
                      buttonName: '사전예약하기',
                      buttonColor: phoneNumber.length >= 5 && isChecked
                          ? PRIMARY_BLUE
                          : LIGHT_GREY,
                      rightIconColor: phoneNumber.length >= 5 && isChecked
                          ? Colors.white
                          : Colors.black,
                      iconSize: 28,
                      fontSize: 17,
                      width: screenW,
                      height: 68,
                      fontColor: phoneNumber.length >= 5 && isChecked
                          ? Colors.white
                          : Colors.black,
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

  void movePage() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) {
          return const ReservationCompleteScreen();
        },
      ),
    );
  }

  Widget agreementCheck() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                isChecked = !isChecked;
              });
            },
            child: Row(
              children: [
                circleCheck(25.0, isChecked),
                const SizedBox(width: 10.0),
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: '[필수] ',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w700,
                          color: Colors.red,
                        ),
                      ),
                      TextSpan(
                        text: '개인정보 수집 및 허용 동의',
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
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
                builder: (context) {
                  return const ReservationAgreementScreen();
                },
              ),
            );
          },
          child: const Text(
            '[약관보기]',
            style: TextStyle(
              fontSize: 15.0,
              fontWeight: FontWeight.w400,
              color: PRIMARY_BLUE,
            ),
          ),
        ),
      ],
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
          Icons.arrow_back_ios_outlined,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget circleCheck(double size, bool isChecked) {
    return Container(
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

class _Title extends StatelessWidget {
  const _Title({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '전화번호를 입력하고,',
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 24,
            color: Color(0xFF6E6E73),
          ),
        ),
        const SizedBox(height: 5.0),
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: '헤어스타일 체험 기능',
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              TextSpan(
                text: '을',
                style: TextStyle(
                  fontSize: 24.0,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF6E6E73),
                ),
              ),
            ],
          ),
        ),
        const Text(
          '사전예약 하세요!',
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 24,
            color: Color(0xFF6E6E73),
          ),
        ),
      ],
    );
  }
}

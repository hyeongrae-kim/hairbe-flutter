import 'package:flutter/material.dart';
import 'package:app_settings/app_settings.dart';
import 'package:go_router/go_router.dart';

import '../const/colors.dart';

void showPermissionDialog(BuildContext context, String purpose) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22.0),
        ),
        child: SizedBox(
          height: 200,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    '$purpose을 위해\n접근 권한을 허용해주세요.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17.0,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          context.pop();
                        },
                        child: Container(
                          decoration: const BoxDecoration(
                            color: LIGHT_GREY,
                            borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(22.0)),
                          ),
                          child: const Center(
                            child: Text(
                              '취소',
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          AppSettings.openAppSettings();
                        },
                        child: Container(
                          decoration: const BoxDecoration(
                            color: PRIMARY_BLUE,
                            borderRadius: BorderRadius.only(
                                bottomRight: Radius.circular(22.0)),
                          ),
                          child: const Center(
                            child: Text(
                              '설정',
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

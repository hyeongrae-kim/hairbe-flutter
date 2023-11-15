import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:app_settings/app_settings.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

void showPermissionDialog(BuildContext context, String purpose) {
  final double screenW = MediaQuery.of(context).size.width;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Platform.isIOS ? iosDialog(purpose, context) : androidDialog(purpose, context);
      // return Dialog(
      //   shape: RoundedRectangleBorder(
      //     borderRadius: BorderRadius.circular(22.0),
      //   ),
      //   child: SizedBox(
      //     width: screenW > DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW,
      //     height: 200,
      //     child: Column(
      //       mainAxisAlignment: MainAxisAlignment.center,
      //       crossAxisAlignment: CrossAxisAlignment.center,
      //       children: [
      //         Expanded(
      //           child: Center(
      //             child: Text(
      //               purpose,
      //               textAlign: TextAlign.center,
      //               style: const TextStyle(
      //                 fontSize: 17.0,
      //                 fontWeight: FontWeight.w500,
      //               ),
      //             ),
      //           ),
      //         ),
      //         SizedBox(
      //           height: 52,
      //           child: Row(
      //             children: [
      //               Expanded(
      //                 child: GestureDetector(
      //                   onTap: () {
      //                     context.pop();
      //                   },
      //                   child: Container(
      //                     decoration: const BoxDecoration(
      //                       color: LIGHT_GREY,
      //                       borderRadius: BorderRadius.only(bottomLeft: Radius.circular(22.0)),
      //                     ),
      //                     child: Center(
      //                       child: Text(
      //                         Intl.message('cancelButton'),
      //                       ),
      //                     ),
      //                   ),
      //                 ),
      //               ),
      //               Expanded(
      //                 child: GestureDetector(
      //                   onTap: () {
      //                     AppSettings.openAppSettings();
      //                   },
      //                   child: Container(
      //                     decoration: const BoxDecoration(
      //                       color: PRIMARY_BLUE,
      //                       borderRadius: BorderRadius.only(bottomRight: Radius.circular(22.0)),
      //                     ),
      //                     child: Center(
      //                       child: Text(
      //                         Intl.message('settingsButton'),
      //                         style: const TextStyle(
      //                           color: Colors.white,
      //                         ),
      //                       ),
      //                     ),
      //                   ),
      //                 ),
      //               ),
      //             ],
      //           ),
      //         ),
      //       ],
      //     ),
      //   ),
      // );
    },
  );
}

Widget androidDialog(String purpose, BuildContext context) {
  return AlertDialog(
    content: Text(purpose),
    actions: [
      TextButton(
        onPressed: () {
          context.pop();
        },
        child: Text(Intl.message('cancelButton')),
      ),
      TextButton(
        onPressed: () async {
          AppSettings.openAppSettings();
        },
        child: Text(Intl.message('settingsButton')),
      ),
    ],
  );
}

Widget iosDialog(String purpose, BuildContext context) {
  return CupertinoAlertDialog(
    content: Text(purpose),
    actions: [
      TextButton(
        onPressed: () {
          context.pop();
        },
        child: Text(Intl.message('cancelButton')),
      ),
      TextButton(
        onPressed: () async {
          AppSettings.openAppSettings();
        },
        child: Text(Intl.message('settingsButton')),
      ),
    ],
  );
}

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

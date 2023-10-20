import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/provider/remote_config_provider.dart';
import 'package:intl/intl.dart';
import 'package:store_redirect/store_redirect.dart';

void showUpdateDialog(BuildContext context, bool isForce) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Platform.isAndroid ? androidDialog(isForce) : iosDialog(isForce);
    },
  );
}

Widget androidDialog(bool isForce) {
  return Consumer(
    builder: (context, ref, _) {
      return AlertDialog(
        title: Text(isForce ? Intl.message('minUpdateDialogDesc') : Intl.message('latestUpdateDialogDesc')),
        content: Text(
          isForce ? Intl.message('minUpdateDialogDesc') : Intl.message('latestUpdateDialogDesc'),
        ),
        actions: [
          if (!isForce)
            TextButton(
              onPressed: () {
                context.pop();
                ref.read(remoteConfigProvider.notifier).setUpdateState(null);
              },
              child: Text(Intl.message('updateLaterButton')),
            ),
          TextButton(
              onPressed: () async {
                // 앱 업데이트
                StoreRedirect.redirect(
                  androidAppId: 'com.atowner.hairbe',
                  iOSAppId: '6452395655',
                );
              },
              child: Text(Intl.message('getUpdateButton')))
        ],
      );
    },
  );
}

Widget iosDialog(bool isForce) {
  return Consumer(
    builder: (context, ref, _) {
      return CupertinoAlertDialog(
        title: Text(isForce ? Intl.message('minUpdateDialogTitle') : Intl.message('latestUpdateDialogTitle')),
        content: Text(
          isForce ? Intl.message('minUpdateDialogDesc') : Intl.message('latestUpdateDialogDesc'),
        ),
        actions: [
          if (!isForce)
            TextButton(
              onPressed: () {
                context.pop();
                ref.read(remoteConfigProvider.notifier).setUpdateState(null);
              },
              child: Text(Intl.message('updateLaterButton')),
            ),
          TextButton(
              onPressed: () async {
                // 앱 업데이트
                StoreRedirect.redirect(
                  androidAppId: 'com.atowner.hairbe',
                  iOSAppId: '6452395655',
                );
              },
              child: Text(Intl.message('getUpdateButton')))
        ],
      );
    },
  );
}

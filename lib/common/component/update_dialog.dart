import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/provider/remote_config_provider.dart';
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
        title: Text(isForce ? '업데이트가 필요' : '새로운 버전 출시'),
        content: Text(
          isForce ? '중요한 변경으로 인해 업데이트를 해야만 앱을 이용할 수 있어요.' : '업데이트를 하고 새로운 기능을 만나보세요.',
        ),
        actions: [
          if (!isForce)
            TextButton(
              onPressed: () {
                context.pop();
                ref.read(remoteConfigProvider.notifier).setUpdateState(null);
              },
              child: const Text('나중에'),
            ),
          TextButton(
              onPressed: () async {
                // 앱 업데이트
                StoreRedirect.redirect(
                  androidAppId: 'com.atowner.hairbe',
                  iOSAppId: '6452395655',
                );
              },
              child: const Text('업데이트'))
        ],
      );
    },
  );
}

Widget iosDialog(bool isForce) {
  return Consumer(
    builder: (context, ref, _) {
      return CupertinoAlertDialog(
        title: Text(isForce ? '업데이트가 필요' : '새로운 버전 출시'),
        content: Text(
          isForce ? '중요한 변경으로 인해 업데이트를 해야만 앱을 이용할 수 있어요.' : '업데이트를 하고 새로운 기능을 만나보세요.',
        ),
        actions: [
          if (!isForce)
            TextButton(
              onPressed: () {
                context.pop();
                ref.read(remoteConfigProvider.notifier).setUpdateState(null);
              },
              child: const Text('나중에'),
            ),
          TextButton(
              onPressed: () async {
                // 앱 업데이트
                StoreRedirect.redirect(
                  androidAppId: 'com.atowner.hairbe',
                  iOSAppId: '6452395655',
                );
              },
              child: const Text('업데이트'))
        ],
      );
    },
  );
}

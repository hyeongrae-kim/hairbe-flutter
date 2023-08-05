import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/view/root_tab.dart';
import 'package:store_redirect/store_redirect.dart';

class UpdateDialog extends StatelessWidget {
  final bool isForceUpdate;

  const UpdateDialog({
    required this.isForceUpdate,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PRIMARY_BLUE.withOpacity(0.5),
      body: Platform.isIOS ? iosDialog(context) : androidDialog(context),
    );
  }

  Widget androidDialog(BuildContext context) {
    return AlertDialog(
      title: Text(isForceUpdate ? '업데이트가 필요' : '새로운 버전 출시'),
      content: Text(
        isForceUpdate
            ? '중요한 변경으로 인해 업데이트를 해야만 앱을 이용할 수 있어요.'
            : '업데이트를 하고 새로운 기능을 만나보세요.',
      ),
      actions: [
        if (!isForceUpdate)
          TextButton(
            onPressed: () {
              Navigator.of(context, rootNavigator: true,).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const RootTab(isForceUpdate: null,),
                ),
                    (route) => false,
              );
            },
            child: const Text('나중에'),
          ),
        TextButton(
            onPressed: () async {
              // Navigator.pop(context);
              // 앱 업데이트
              StoreRedirect.redirect(
                androidAppId: 'com.atowner.hairbe',
                iOSAppId: '6452395655',
              );
            },
            child: const Text('업데이트'))
      ],
    );
  }

  Widget iosDialog(BuildContext context) {
    return CupertinoAlertDialog(
      title: Text(isForceUpdate ? '업데이트가 필요' : '새로운 버전 출시'),
      content: Text(
        isForceUpdate
            ? '중요한 변경으로 인해 업데이트를 해야만 앱을 이용할 수 있어요.'
            : '업데이트를 하고 새로운 기능을 만나보세요.',
      ),
      actions: [
        if (!isForceUpdate)
          TextButton(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const RootTab(isForceUpdate: null,),
                ),
                    (route) => false,
              );
            },
            child: const Text('나중에'),
          ),
        TextButton(
            onPressed: () async {
              // Navigator.pop(context);
              // 앱 업데이트
              StoreRedirect.redirect(
                androidAppId: 'com.atowner.hairbe',
                iOSAppId: '6452395655',
              );
            },
            child: const Text('업데이트'))
      ],
    );
  }
}

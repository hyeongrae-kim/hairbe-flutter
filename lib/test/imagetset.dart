import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/view/error_screen.dart';

import '../haireditor/model/hair_editor_request_files_model.dart';
import '../haireditor/provider/hair_editor_provider.dart';

class ImageTest extends ConsumerStatefulWidget {
  const ImageTest({Key? key}) : super(key: key);

  @override
  ConsumerState<ImageTest> createState() => _ImageTestState();
}

class _ImageTestState extends ConsumerState<ImageTest> {
  int img = 1;

  @override
  void initState() {
    super.initState();
    // FirebaseMessaging.onMessage.listen(
    //       (RemoteMessage message) async {
    //     RemoteNotification? notification = message.notification;
    //
    //     if (notification != null) {
    //       FlutterLocalNotificationsPlugin().show(
    //         notification.hashCode,
    //         notification.title,
    //         notification.body,
    //         const NotificationDetails(
    //           android: AndroidNotificationDetails(
    //             'high_importance_channel',
    //             'high_importance_notification',
    //             importance: Importance.max,
    //           ),
    //           iOS: DarwinNotificationDetails(
    //           ),
    //         ),
    //       );
    //       setState(() {
    //         // messageString = message.notification!.body!;
    //         // print("Foreground 메시지 수신: $messageString");
    //       });
    //     }
    //   },
    // );
  }

  @override
  Widget build(BuildContext context) {
    HairEditorRequestFilesModel? hairEditerRequestModel = ref.watch(hairEditorRequestFilesProvider);

    if(hairEditerRequestModel==null){
      return ErrorScreen(errorText: 'asdf');
    }

    File mask = hairEditerRequestModel.maskImg;
    File canny = hairEditerRequestModel.cannyImg;
    File original = hairEditerRequestModel.originalImg;

    return DefaultLayout(
      appbar: AppBar(),
      child: Column(
        children: [
          const SizedBox(height: 10.0),
          if (img == 1) Image.file(mask),
          if (img == 2) Image.file(canny),
          if (img == 3) Image.file(original),
          const SizedBox(height: 20.0),
          TextButton(
            onPressed: () {
              setState(() {
                img = 1;
              });
            },
            child: Text('mask'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                img = 2;
              });
            },
            child: Text('canny'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                img = 3;
              });
            },
            child: Text('original'),
          ),
        ],
      ),
    );
  }
}

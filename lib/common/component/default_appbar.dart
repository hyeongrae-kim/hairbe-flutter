import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

AppBar defaultAppBar({
  String? title,
  bool? hasPopButton,
  List<Widget>? actions,
  required BuildContext context,
}) {
  return AppBar(
    elevation: 0,
    backgroundColor: Colors.white,
    centerTitle: title != null ? true : null,
    surfaceTintColor: Colors.white,
    title: title != null
        ? Text(
            title,
            style: const TextStyle(
              fontSize: 17.0,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          )
        : null,
    leading: hasPopButton == false
        ? null
        : IconButton(
            onPressed: () {
              context.pop();
            },
            icon: const Icon(
              Icons.arrow_back_ios_outlined,
              color: Colors.black,
              size: 24.0,
            ),
          ),
    actions: actions,
  );
}

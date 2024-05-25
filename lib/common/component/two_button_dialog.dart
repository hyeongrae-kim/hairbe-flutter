import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../const/colors.dart';
import '../const/default_values.dart';

void showTwoButtonDialog(BuildContext context, String dialogText, String confirmButtonText, void Function() onTap) {
  final double screenW = MediaQuery.of(context).size.width;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        child: SizedBox(
          width: screenW>DEFAULT_DIALOG_MAX_WIDTH ? DEFAULT_DIALOG_MAX_WIDTH : screenW,
          child: IntrinsicHeight(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: 24.0,
                    right: 24.0,
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 48.0),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              dialogText,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17.0,
                                fontWeight: FontWeight.w500,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 48.0),
                    ],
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
                                  bottomLeft: Radius.circular(16.0)),
                            ),
                            child: Center(
                              child: Text(
                                Intl.message('cancelButton'),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: onTap,
                          child: Container(
                            decoration: const BoxDecoration(
                              color: PRIMARY_BLUE,
                              borderRadius: BorderRadius.only(
                                  bottomRight: Radius.circular(16.0)),
                            ),
                            child: Center(
                              child: Text(
                                confirmButtonText,
                                style: const TextStyle(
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
        ),
      );
    },
  );
}

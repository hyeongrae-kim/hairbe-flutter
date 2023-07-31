import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/model/base_model.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/hair/model/hairbook_model.dart';
import 'package:hairbe_front/hair/provider/hairbook_provider.dart';

import '../../common/utills/ga_log_event.dart';

class HairBookScreen extends ConsumerWidget {
  const HairBookScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(hairBookProvider);

    if (data is ModelLoading) {
      return const DefaultLayout(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    } else if (data is ModelError) {
      return ErrorScreen(errorText: data.message);
    }

    final hairStylesModel = data as Model<List<HairBookModel>>;
    final hairStyles = hairStylesModel.data!;

    final double screenW = MediaQuery.of(context).size.width;

    logScreenView("HairBookScreen");

    return DefaultLayout(
      appbar: renderAppBar(context),
      child: hairStyles.isEmpty
          ? const Center(
              child: Text(
                '헤어 사진이 존재하지 않습니다.\n추후 추가될 예정입니다.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 17.0,
                ),
              ),
            )
          : GridView.builder(
              itemCount: hairStyles.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1 / 1,
              ),
              itemBuilder: (BuildContext context, int index) {
                return Padding(
                  padding: (index + 1) % 3 != 0
                      ? const EdgeInsets.only(
                          bottom: 3.0,
                          right: 3.0,
                        )
                      : const EdgeInsets.only(bottom: 3.0),
                  child: SizedBox(
                    width: screenW / 3,
                    height: screenW / 3,
                    child: Image.network(
                      hairStyles[index].imgUrl,
                      fit: BoxFit.fitWidth,
                      errorBuilder: (BuildContext context, Object? object, StackTrace? stackTrace){
                        return Container(
                          width: screenW/3,
                          height: screenW/3,
                          color: DARK_GREY,
                        );
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  AppBar renderAppBar(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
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
}

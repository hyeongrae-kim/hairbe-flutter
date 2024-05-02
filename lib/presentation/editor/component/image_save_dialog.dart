import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/editor/provider/editor_photo_save_provider.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/component/hb_responsive_button.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';
import 'package:hairbe_front/presentation/ui/size/hb_size.dart';

class ImageSaveDialog extends ConsumerWidget {
  const ImageSaveDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editorPhotoSaveState = ref.watch(editorPhotoSaveStateProvider);

    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40.0),
      shape: RoundedRectangleBorder(
        borderRadius: HbRound.borderRadiusL,
      ),
      child: IntrinsicHeight(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              CircularProgressIndicator(
                color: HbColor.primaryColor,
                value: editorPhotoSaveState.progressValue,
                strokeWidth: 8.0,
              ),
              const SizedBox(height: 20.0),
              Text(
                editorPhotoSaveState.message,
                style: const TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 20.0),
              HbResponsiveButton(
                onTap: () {
                  if (editorPhotoSaveState.canPop) context.pop();
                },
                buttonText: '확인',
                buttonTextStyle: TextStyle(
                  fontSize: 15.0,
                  fontWeight: FontWeight.w500,
                  color: editorPhotoSaveState.canPop ? Colors.white : Colors.black,
                ),
                btnSize: HbSize.btnS.size,
                borderRadius: HbRound.borderRadiusM,
                color: editorPhotoSaveState.canPop ? HbColor.primaryColor : HbColor.lightGrey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

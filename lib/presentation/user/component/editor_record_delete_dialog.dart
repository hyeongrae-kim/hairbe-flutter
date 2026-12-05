import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/ui/dialog/hb_horizon_two_btn_dialog.dart';
import 'package:hairbe_front/presentation/user/provider/user_editor_record_provider.dart';

class EditorRecordDeleteDialog extends ConsumerWidget {
  final String imageName;

  const EditorRecordDeleteDialog({
    required this.imageName,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return HbHorizonTwoBtnDialog(
      title: '사진 삭제',
      guide: '해당 사진들을 삭제하시겠어요?\n삭제한 사진은 복구가 불가능합니다.',
      leftBtnText: '취소',
      rightBtnText: '사진 삭제',
      onLeftBtnTap: () {
        context.pop();
      },
      onRightBtnTap: () {
        ref.read(userEditorRecordProvider.notifier).deleteRequestResult(imageName);
        context.pop();
      },
    );
  }
}

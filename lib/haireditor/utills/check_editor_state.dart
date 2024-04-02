// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../../common/const/default_values.dart';
// import '../provider/hair_editor_provider.dart';
// import '../provider/hair_editor_state_provider.dart';
//
// Future<void> checkEditorState(WidgetRef ref) async {
//   final pref = await SharedPreferences.getInstance();
//   await pref.reload();
//
//   String? imgName = pref.getString(EDITOR_IMAGE_NAME_KEY);
//   String? part = pref.getString(EDITOR_PART_KEY);
//   bool? updated = pref.getBool(EDITOR_UPDATE_KEY);
//
//   if(imgName==null || part==null || updated==null){
//     /// Editor 생성 중 앱을 종료시키지 않음.
//     return;
//   }
//   if(updated){
//     /// Editor 생성 중 앱을 종료시켰지만 FCM을 통해 정상적으로 데이터를 받음.
//     ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
//   } else {
//     /// Editor 생성 중 앱을 종료시켰고, 아직 로딩중이지만 혹시나 모를 데이터 누락을 위해 점검.
//     bool? result = await ref.read(hairEditorProvider.notifier).getResultImgTF(imgName: imgName, part: part,);
//     if(result==null){
//       return;
//     } else if(!result){
//       /// 아직 로딩중.
//       ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.loading);
//     } else{
//       /// FCM에러로 데이터가 제대로 도착하지 못한 상황. 사진은 완료됨.
//       /// 서버로부터 사진 받아온 후 Editor State 수정
//       bool success = await ref.read(hairEditorProvider.notifier).saveResultImgFromServer(imgName, part);
//       if(success){
//         await pref.setBool('image_updated', true);
//         ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.complete);
//       } else {
//         /// 이미지 저장 과정에서 에러가 발생한 경우
//         /// 일단 사람들이 사용가능하게 만들어놓자
//         ref.read(hairEditorStateProvider.notifier).update((state) => HairEditorState.init);
//         await pref.remove(EDITOR_IMAGE_NAME_KEY);
//         await pref.remove(EDITOR_PART_KEY);
//         await pref.remove(EDITOR_UPDATE_KEY);
//       }
//     }
//   }
// }
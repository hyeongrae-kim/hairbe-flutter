import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/haireditor/model/hair_editor_woman_request_model.dart';

final hairEditorWomanStateProvider = StateProvider<HairEditorWomanRequestModel>((ref) => HairEditorWomanRequestModel(
      imgName: '',
      userName: '',
      token: '',
      thumbnailName: '',
    ));

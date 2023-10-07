import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/model/remote_config_model.dart';

import '../utills/check_remote_config.dart';

final remoteConfigProvider = StateNotifierProvider<RemoteConfigStateNotifier, RemoteConfigModel?>((ref) => RemoteConfigStateNotifier());

class RemoteConfigStateNotifier extends StateNotifier<RemoteConfigModel?> {
  RemoteConfigStateNotifier() : super(null);

  Future<void> getRemoteConfig() async {
    var (isForceUpdate, serverRepairMessage) = await checkRemoteConfig();
    RemoteConfigModel remoteConfig = RemoteConfigModel(
      serverRepairMessage: serverRepairMessage,
      isForceUpdate: isForceUpdate,
    );
    state = remoteConfig;
  }

  setUpdateState(bool? isForceUpdate) {
    state = state!.copyWith(serverRepairMessage: state!.serverRepairMessage, isForceUpdate: isForceUpdate);
  }
}

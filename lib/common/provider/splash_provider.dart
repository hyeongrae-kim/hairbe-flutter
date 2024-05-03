import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/model/splash_state.dart';
import 'package:hairbe_front/common/model/update_state_enum.dart';
import 'package:hairbe_front/common/repository/app_info_repository_impl.dart';
import 'package:hairbe_front/common/initialize/initialize_util.dart';

final splashNotifierProvider = AsyncNotifierProvider<SplashNotifier, SplashState>(SplashNotifier.new);

class SplashNotifier extends AsyncNotifier<SplashState> {
  @override
  FutureOr<SplashState> build() async {
    return await checkSplashState();
  }

  Future<SplashState> checkSplashState() async {
    // optional
    // state = const AsyncLoading();
    final AppInfoRepositoryImpl appInfoRepositoryImpl = ref.read(appInfoRepositoryImplProvider);

    final String serverRepair = appInfoRepositoryImpl.getServerRepairMessage();
    if (serverRepair != REMOTE_CONFIG_SAFE_MSG) {
      return SplashState.repair(serverRepair);
    }

    final String minAppVersion = appInfoRepositoryImpl.getMinVersion();
    final String latestAppVersion = appInfoRepositoryImpl.getLatestVersion();
    final String currentAppVersion = await appInfoRepositoryImpl.getCurrentVersion();
    final String updateMsg = appInfoRepositoryImpl.getUpdateMessage();

    UpdateState updateState = InitializeUtil.checkUpdateState(
      minAppVersion: minAppVersion,
      latestAppVersion: latestAppVersion,
      currentAppVersion: currentAppVersion,
    );

    if (updateState == UpdateState.latestVersion) {
      // state = AsyncData(SplashState.complete());
      return SplashState.complete();
    } else {
      // state = AsyncData(SplashState.newVersion(updateMsg, updateState));
      return SplashState.newVersion(updateMsg, updateState);
    }
  }
}

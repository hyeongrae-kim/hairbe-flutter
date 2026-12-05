import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/model/splash_state.dart';
import 'package:hairbe_front/common/model/update_state_enum.dart';
import 'package:hairbe_front/common/initialize/initialize_util.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/repository/app_info_repository.dart';

final splashNotifierProvider = AsyncNotifierProvider<SplashNotifier, SplashState>(SplashNotifier.new);

class SplashNotifier extends AsyncNotifier<SplashState> {
  @override
  FutureOr<SplashState> build() async {
    return await checkSplashState();
  }

  Future<SplashState> checkSplashState() async {
    // optional
    // state = const AsyncLoading();
    final AppInfoRepository appInfoRepository = ref.read(appInfoRepositoryProvider);

    final String serverRepair = appInfoRepository.getServerRepairMessage();
    if (serverRepair != REMOTE_CONFIG_SAFE_MSG) {
      return SplashState.repair(serverRepair);
    }

    final String minAppVersion = appInfoRepository.getMinVersion();
    final String latestAppVersion = appInfoRepository.getLatestVersion();
    final String currentAppVersion = await appInfoRepository.getCurrentVersion();
    final String updateMsg = appInfoRepository.getUpdateMessage();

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

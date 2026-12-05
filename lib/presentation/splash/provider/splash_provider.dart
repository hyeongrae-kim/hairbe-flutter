import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/presentation/splash/provider/splash_state.dart';
import 'package:hairbe_front/presentation/splash/provider/update_state.dart';
import 'package:hairbe_front/core/di/repository_providers.dart';
import 'package:hairbe_front/domain/repository/app_info_repository.dart';

final splashProvider = AsyncNotifierProvider<SplashNotifier, SplashState>(SplashNotifier.new);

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

    UpdateState updateState = checkUpdateState(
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

  static UpdateState checkUpdateState({
    required String minAppVersion,
    required String latestAppVersion,
    required String currentAppVersion,
  }) {
    final List<String> minParts = minAppVersion.split('.');
    final majorMin = int.parse(minParts[0]);
    final minorMin = int.parse(minParts[1]);
    final patchMin = int.parse(minParts[2]);

    final List<String> latestParts = latestAppVersion.split('.');
    final majorLatest = int.parse(latestParts[0]);
    final minorLatest = int.parse(latestParts[1]);
    final patchLatest = int.parse(latestParts[2]);

    final List<String> currentParts = currentAppVersion.split('.');
    final majorCur = int.parse(currentParts[0]);
    final minorCur = int.parse(currentParts[1].split('+')[0]);
    final patchCur = int.parse(currentParts[2].split('+')[1]);

    /// Force Update 알고리즘
    /// minAppVersion보다 낮으면 force update
    /// latestsAppVersion보다 낮으면 optional update
    if (majorMin > majorCur ||
        (majorMin >= majorCur && minorMin > minorCur) ||
        (majorMin >= majorCur && minorMin >= minorCur && patchMin > patchCur)) {
      /// Force Update
      return UpdateState.forceUpdate;
    } else if (majorLatest > majorCur ||
        (majorLatest >= majorCur && minorLatest > minorCur || (majorLatest >= majorCur && minorLatest >= minorCur && patchLatest > patchCur))) {
      /// Update
      return UpdateState.optionalUpdate;
    } else {
      return UpdateState.latestVersion;
    }
  }
}

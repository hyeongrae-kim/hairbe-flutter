import 'package:hairbe_front/common/model/update_state_enum.dart';

class InitializeUtil {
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
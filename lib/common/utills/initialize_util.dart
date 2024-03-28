import 'package:hairbe_front/common/model/update_state_enum.dart';

class InitializeUtil {
  static UpdateState checkUpdateState({
    required String minAppVersion,
    required String latestAppVersion,
    required String currentAppVersion,
  }) {
    final majorMin = int.parse(minAppVersion[0]);
    final minorMin = int.parse(minAppVersion[2]);
    final patchMin = int.parse(minAppVersion[4]);

    final majorLatest = int.parse(latestAppVersion[0]);
    final minorLatest = int.parse(latestAppVersion[2]);
    final patchLatest = int.parse(latestAppVersion[4]);

    final majorCur = int.parse(currentAppVersion[0]);
    final minorCur = int.parse(currentAppVersion[2]);
    final patchCur = int.parse(currentAppVersion[4]);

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
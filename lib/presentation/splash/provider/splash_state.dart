import 'package:hairbe_front/presentation/splash/provider/update_state.dart';

sealed class SplashState {
  factory SplashState.repair(String repairMsg) = ServerRepair;
  factory SplashState.newVersion(String updateMsg, UpdateState updateState) = HaveNewVersion;
  factory SplashState.complete() = SplashComplete;
}

class ServerRepair implements SplashState {
  final String repairMsg;
  ServerRepair(this.repairMsg);
}
class HaveNewVersion implements SplashState {
  final String updateMsg;
  final UpdateState updateState;
  HaveNewVersion(this.updateMsg, this.updateState);
}
class SplashComplete implements SplashState {
  SplashComplete();
}
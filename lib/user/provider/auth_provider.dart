import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/model/remote_config_model.dart';

import '../../common/provider/remote_config_provider.dart';

final authProvider = ChangeNotifierProvider<AuthProvider>((ref) {
  return AuthProvider(ref: ref);
});

class AuthProvider extends ChangeNotifier {
  final Ref ref;

  AuthProvider({
    required this.ref,
  }) {
    ref.listen(remoteConfigProvider, (previous, next) {
      if (previous?.serverRepairMessage != next?.serverRepairMessage || previous?.isForceUpdate != next?.isForceUpdate) {
        notifyListeners();
      }
    });
  }

  Future<String?> redirectLogic(BuildContext context, GoRouterState state) async {
    print(state.fullPath);
    print(state.fullPath.toString() == '/splash');
    if (state.fullPath.toString() == '/splash') {
      RemoteConfigModel? remoteConfig = ref.read(remoteConfigProvider);
      if (remoteConfig == null) {
        return null;
      }
      if (remoteConfig.serverRepairMessage != SERVER_SAFE_MSG) {
        return Uri(path: '/server_repair', queryParameters: {'message': remoteConfig.serverRepairMessage}).toString();
      }
      if (remoteConfig.isForceUpdate == null) {
        return '/';
      }
      return null;
    }
    return null;
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/provider/splash_provider.dart';
import 'package:hairbe_front/common/storages/storages.dart';
import 'package:hairbe_front/user/datasource/user_local_data_source.dart';

import '../../user/provider/user_provider.dart';

/// providers which needed to initialize
final appStartupProvider = FutureProvider((ref) async {
  await Future.wait([
    /// app local databases
    ref.watch(sharedPreferencesProvider.future),
    ref.watch(appDirProvider.future),
    ref.watch(tempDirProvider.future),

    /// remote databases
    ref.watch(firebaseRemoteConfigProvider.future),
  ]);

  await ref.watch(splashNotifierProvider.future);
  await ref.watch(userNotifierProvider.future);
});

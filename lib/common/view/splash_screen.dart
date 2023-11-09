import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hairbe_front/common/component/update_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/const/default_values.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/common/provider/remote_config_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      checkUpdate();
    });
  }

  // update dialog 띄우기 위함.
  void checkUpdate() async {
    await ref.read(remoteConfigProvider.notifier).getRemoteConfig();
    final resp = ref.read(remoteConfigProvider);
    if(resp==null){
      return;
    }
    if(resp.serverRepairMessage==SERVER_SAFE_MSG && resp.isForceUpdate!=null){
      if(context.mounted) showUpdateDialog(context, resp.isForceUpdate!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const DefaultLayout(
      backgroundColor: PRIMARY_BLUE,
      child: Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
    );
  }
}

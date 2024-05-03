import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/core/router/route_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_payment_screen.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/editor/editor_result_screen.dart';

final outboundRouteProvider = Provider<OutboundRouteService>((ref) {
  final goRoute = ref.watch(routerProvider);
  return OutboundRouteService(FirebaseMessaging.instance, goRoute, ref);
});

class OutboundRouteService {
  final FirebaseMessaging _firebaseMessagingInstance;
  final GoRouter _goRoute;
  final Ref _ref;

  OutboundRouteService(this._firebaseMessagingInstance, this._goRoute, this._ref);

  void initializeOutboundRoute() async {
    await _openFromTerminatedWithFcm();
    _openFromNotTerminatedWithFcm();
  }

  Future<void> _openFromTerminatedWithFcm() async {
    final RemoteMessage? message = await _firebaseMessagingInstance.getInitialMessage();

    if(message!=null && message.data['type'] == 'editor'){
      String imageName = message.data['imgName'];
      await _ref.read(editorResultProvider.notifier).fetchDataWhenComplete(imageName);
      _goRoute.push(EditorResultScreen.routeName);
    }
  }

  void _openFromNotTerminatedWithFcm() {
    FirebaseMessaging.onMessageOpenedApp.listen(_onMessage);
  }

  void _onMessage(RemoteMessage message) async {
    String? type = message.data['type'];
    if (type != null && type == 'editor') {
      String imageName = message.data['imgName'];
      await _ref.read(editorResultProvider.notifier).fetchDataWhenComplete(imageName);

      final length = _goRoute.routerDelegate.currentConfiguration.matches.length;
      String currentRoutePath = _goRoute.routerDelegate.currentConfiguration.matches[length - 1].matchedLocation;
      if(currentRoutePath==EditorPaymentScreen.routeName){
        // 결제 화면에서는 routing불가
        return;
      } else if(currentRoutePath==EditorResultScreen.routeName){
        // editor result screen에서 대기중 일때
        // 다른 결과를 보고있을 때

      } else {
        // 그 외의 페이지들
        await _ref.read(editorResultProvider.notifier).fetchDataWhenComplete(imageName);
        _goRoute.push(EditorResultScreen.routeName);
      }
    }
  }
}

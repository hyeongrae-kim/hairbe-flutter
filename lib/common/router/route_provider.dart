import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/init_agree_dialog.dart';
import 'package:hairbe_front/common/component/update_dialog.dart';
import 'package:hairbe_front/common/model/splash_state.dart';
import 'package:hairbe_front/common/model/user_state.dart';
import 'package:hairbe_front/common/provider/splash_provider.dart';
import 'package:hairbe_front/common/utills/common_util.dart';
import 'package:hairbe_front/common/view/album_screen.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/server_repair_screen.dart';
import 'package:hairbe_front/common/view/splash_screen.dart';
import 'package:hairbe_front/common/view/terms_screen.dart';
import 'package:hairbe_front/faceshape/view/analysis_report_screen.dart';
import 'package:hairbe_front/faceshape/view/cheekbone_select_screen.dart';
import 'package:hairbe_front/faceshape/view/chin_select_screen.dart';
import 'package:hairbe_front/haireditor/view/editor_result_screen.dart';
import 'package:hairbe_front/haireditor/view/editor_screen.dart';
import 'package:hairbe_front/haireditor/view/editor_select_screen.dart';
import 'package:hairbe_front/haireditor/view/image_crop_screen.dart';
import 'package:hairbe_front/haireditor/view/women_editor_screen.dart';
import 'package:hairbe_front/test/imagetset.dart';
import 'package:hairbe_front/faceshape/view/face_shape_report_history_screen.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';
import 'package:intl/intl.dart';

import '../../env/Env.dart';
import '../utills/string_to_boolean.dart';
import '../view/root_tab.dart';
import '../provider/app_startup_provider.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  final bool debugMode = Env.instance.getType() == BuildType.dev || kDebugMode;
  final List<FirebaseAnalyticsObserver> observers = debugMode ? [] : [FirebaseAnalyticsObserver(analytics: analytics)];
  final appStartupState = ref.watch(appStartupProvider);

  return GoRouter(
    observers: observers,
    initialLocation: SplashScreen.routeName,
    // refreshListenable: 여기에 들어가는 상태값이 변경될 때 마다도 Redirect 실행
    // refreshListenable: provider,
    // redirect: 네비게이션을 할 때 마다 실행되는 것
    redirect: (BuildContext context, GoRouterState state) {
      if (state.fullPath.toString() == SplashScreen.routeName) {
        if (appStartupState.isLoading) {
          return null;
        } else if (appStartupState.hasValue) {
          final splashState = ref.read(splashNotifierProvider).value;
          final userState = ref.read(userNotifierProvider).value;
          if (splashState == null || userState == null) {
            return Uri(
              path: ErrorScreen.routeName,
              queryParameters: {'error_text': Intl.message('errorMsgInitializeApp'), 'off_back': true.toString()},
            ).toString();
          }
          switch (splashState) {
            case ServerRepair():
              return Uri(path: ServerRepairScreen.routeName, queryParameters: {'message': splashState.repairMsg}).toString();
            case HaveNewVersion():
              return UpdateDialog.routeName;
            case SplashComplete():
              switch (userState) {
                case UserInit():
                  return InitAgreeDialog.routeName;
                case UserExist():
                  return '/';
              }
          }
        } else {
          final splashState = ref.read(splashNotifierProvider);
          if(splashState.hasValue && splashState.value!=null){
            final state = splashState.value!;
            switch (state) {
              case ServerRepair():
                return Uri(path: ServerRepairScreen.routeName, queryParameters: {'message': state.repairMsg}).toString();
              case HaveNewVersion():
                return UpdateDialog.routeName;
              case SplashComplete():
                return Uri(
                  path: ErrorScreen.routeName,
                  queryParameters: {'error_text': Intl.message('errorMsgInitializeApp'), 'off_back': true.toString()},
                ).toString();
            }
          }
          return Uri(
            path: ErrorScreen.routeName,
            queryParameters: {'error_text': Intl.message('errorMsgInitializeApp'), 'off_back': true.toString()},
          ).toString();
        }
      }
      return null;
    },
    routes: [
      /// Initial Route
      GoRoute(
        path: SplashScreen.routeName,
        pageBuilder: (context, state) => const NoTransitionPage(child: SplashScreen()),
      ),

      /// Common Pages
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => const NoTransitionPage(child: RootTab()),
      ),
      GoRoute(
        path: ServerRepairScreen.routeName,
        builder: (context, state) => ServerRepairScreen(serverMessage: state.uri.queryParameters['message']!),
      ),
      GoRoute(
        path: InitAgreeDialog.routeName,
        pageBuilder: (context, state) => const NoTransitionPage(child: InitAgreeDialog()),
      ),
      GoRoute(
        path: UpdateDialog.routeName,
        builder: (context, state) => const UpdateDialog(),
      ),

      /// Camera Pages
      GoRoute(
        path: '/camera/:type',
        builder: (context, state) => CameraScreen(type: state.pathParameters['type']!),
      ),
      GoRoute(
        path: ImageCropScreen.routeName,
        pageBuilder: (context, state) {
          return NoTransitionPage(child: ImageCropScreen(imgFilePath: state.uri.queryParameters['image_path']!));
        },
      ),
      GoRoute(
        path: AlbumScreen.routeName,
        builder: (context, state) => const AlbumScreen(),
      ),

      /// Editor Routes
      GoRoute(
        path: EditorSelectScreen.routeName,
        builder: (context, state) => const EditorSelectScreen(),
      ),
      GoRoute(
        path: EditorScreen.routeName,
        builder: (context, state) => const EditorScreen(),
      ),
      GoRoute(
        path: WomenEditorScreen.routeName,
        builder: (context, state) => const WomenEditorScreen(),
      ),
      GoRoute(
        path: EditorResultScreen.routeName,
        builder: (context, state) => const EditorResultScreen(),
      ),

      /// Report Routes
      GoRoute(
        path: '/cheekbone',
        builder: (context, state) => const CheekboneSelectScreen(),
      ),
      GoRoute(
        path: '/chin',
        builder: (context, state) => ChinSelectScreen(
          hasCheek: toBoolean(state.uri.queryParameters['cheek']!),
          chinName: state.uri.queryParameters['chinName']!,
        ),
      ),
      GoRoute(
        path: '/analysis_report',
        builder: (context, state) => AnalysisReportScreen(reportType: state.uri.queryParameters['report_type']),
      ),
      GoRoute(
        path: '/report_history',
        builder: (context, state) => const FaceShapeReportHistoryScreen(),
      ),

      /// Etc Page Routes
      GoRoute(
        path: '/terms',
        builder: (context, state) => const TermsScreen(),
      ),
      // GoRoute(
      //   path: '/private_agreement',
      //   builder: (context, state) => const PrivateAgreementScreen(),
      // ),
      GoRoute(
        path: ErrorScreen.routeName,
        builder: (context, state) => ErrorScreen(
          errorText: state.uri.queryParameters['error_text'],
          offPageMove: state.uri.queryParameters['off_back'] != null ? CommonUtil.stringToBool(state.uri.queryParameters['off_back']!) : null,
        ),
      ),
      GoRoute(
        path: '/image_test',
        builder: (context, state) => const ImageTest(),
      ),
    ],
  );
});

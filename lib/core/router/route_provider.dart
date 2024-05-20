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
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/server_repair_screen.dart';
import 'package:hairbe_front/common/view/splash_screen.dart';
import 'package:hairbe_front/common/view/terms_screen.dart';
import 'package:hairbe_front/faceshape/view/analysis_report_screen.dart';
import 'package:hairbe_front/faceshape/view/cheekbone_select_screen.dart';
import 'package:hairbe_front/faceshape/view/chin_select_screen.dart';
import 'package:hairbe_front/haireditor/view/editor_screen.dart';
import 'package:hairbe_front/haireditor/view/image_crop_screen.dart';
import 'package:hairbe_front/faceshape/view/face_shape_report_history_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_payment_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_photo_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_result_screen.dart';
import 'package:hairbe_front/presentation/editor/view/editor_style_pick_screen.dart';
import 'package:hairbe_front/presentation/home/home_screen.dart';
import 'package:hairbe_front/presentation/photo/hb_camera_screen.dart';
import 'package:hairbe_front/presentation/photo/photo_detail_screen.dart';
import 'package:hairbe_front/presentation/settings/settings_screen.dart';
import 'package:hairbe_front/presentation/user/user_record_screen.dart';
import 'package:hairbe_front/user/provider/user_provider.dart';
import 'package:intl/intl.dart';

import '../../common/provider/app_startup_provider.dart';
import '../../common/utills/string_to_boolean.dart';
import '../../common/view/root_tab.dart';
import '../../env/build_config.dart';
import '../../presentation/editor/view/editor_init_screen.dart';
import '../../presentation/photo/album_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  final bool debugMode = BuildConfig.instance.getType() != BuildConfigType.prod || kDebugMode;
  final List<FirebaseAnalyticsObserver> observers = debugMode ? [] : [FirebaseAnalyticsObserver(analytics: analytics)];
  final appStartupState = ref.watch(appStartupProvider);
  final navigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: navigatorKey,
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

      /// Init Pages
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => const NoTransitionPage(child: HomeScreen()),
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

      /// Camera Pages Old version
      GoRoute(
        path: '/camera/:type',
        builder: (context, state) => CameraScreen(type: state.pathParameters['type']!),
      ),

      /// Camera Pages New Version
      GoRoute(
        path: HbCameraScreen.routeName,
        builder: (context, state) => const HbCameraScreen(),
      ),
      GoRoute(
        path: AlbumScreen.routeName,
        builder: (context, state) => const AlbumScreen(),
      ),
      GoRoute(
        path: PhotoDetailScreen.routeName,
        builder: (_, state) => const PhotoDetailScreen(),
      ),

      /// Editor Routes
      GoRoute(
        path: EditorInitScreen.routeName,
        builder: (context, state) => const EditorInitScreen(),
      ),
      GoRoute(
        path: EditorStylePickScreen.routeName,
        builder: (context, state) => const EditorStylePickScreen(),
      ),
      GoRoute(
        path: EditorPaymentScreen.routeName,
        builder: (context, state) => const EditorPaymentScreen(),
      ),
      GoRoute(
        path: EditorResultScreen.routeName,
        builder: (context, state) => const EditorResultScreen(),
      ),
      GoRoute(
        path: EditorResultPhotoScreen.routeName,
        builder: (context, state) => const EditorResultPhotoScreen(),
      ),

      /// User Routes
      GoRoute(
        path: UserRecordScreen.routeName,
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            child: const UserRecordScreen(),
            transitionDuration: const Duration(milliseconds: 150),
            reverseTransitionDuration: const Duration(milliseconds: 150),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          );
        },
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
      GoRoute(
        path: SettingsScreen.routeName,
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            child: const SettingsScreen(),
            transitionDuration: const Duration(milliseconds: 150),
            reverseTransitionDuration: const Duration(milliseconds: 150),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          );
        },
      ),
      GoRoute(
        path: ErrorScreen.routeName,
        builder: (context, state) => ErrorScreen(
          errorText: state.uri.queryParameters['error_text'],
          offPageMove: state.uri.queryParameters['off_back'] != null ? CommonUtil.stringToBool(state.uri.queryParameters['off_back']!) : null,
        ),
      ),
    ],
  );
});

// class _NavigatorLocationObserver extends NavigatorObserver {
//   @override
//   void didPush(Route route, Route? previousRoute) {
//     super.didPush(route, previousRoute);
//   }
//
//   @override
//   void didPop(Route route, Route? previousRoute) {
//     super.didPop(route, previousRoute);
//   }
// }
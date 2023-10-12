import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/view/camera_screen.dart';
import 'package:hairbe_front/common/view/error_screen.dart';
import 'package:hairbe_front/common/view/server_repair_screen.dart';
import 'package:hairbe_front/common/view/splash_screen.dart';
import 'package:hairbe_front/common/view/terms_screen.dart';
import 'package:hairbe_front/faceshape/view/analysis_report_screen.dart';
import 'package:hairbe_front/faceshape/view/cheekbone_select_screen.dart';
import 'package:hairbe_front/faceshape/view/chin_select_screen.dart';
import 'package:hairbe_front/haireditor/view/bang_edit_screen.dart';
import 'package:hairbe_front/haireditor/view/edit_result_screen.dart';
import 'package:hairbe_front/haireditor/view/editor_select_screen.dart';
import 'package:hairbe_front/haireditor/view/image_crop_screen.dart';
import 'package:hairbe_front/test/imagetset.dart';
import 'package:hairbe_front/user/view/review_event_screen.dart';
import 'package:hairbe_front/user/view/user_face_history_screen.dart';

import '../../env/Env.dart';
import '../../user/provider/auth_provider.dart';
import '../view/private_agreement_screen.dart';
import '../view/root_tab.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  final List<FirebaseAnalyticsObserver> observers = Env.instance.getType() == BuildType.dev ? [] : [FirebaseAnalyticsObserver(analytics: analytics)];
  final provider = ref.read(authProvider);

  return GoRouter(
    observers: observers,
    initialLocation: '/splash',
    // refreshListenable: 여기에 들어가는 상태값이 변경될 때 마다도 Redirect 실행
    refreshListenable: provider,
    // redirect: 네비게이션을 할 때 마다 실행되는 것
    redirect: provider.redirectLogic,
    routes: [
      /// Initial Route
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => const NoTransitionPage(child: SplashScreen()),
      ),

      /// Common Pages
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => const NoTransitionPage(child: RootTab()),
      ),
      GoRoute(
        path: '/server_repair',
        builder: (context, state) => ServerRepairScreen(serverMessage: state.uri.queryParameters['message']!),
      ),

      /// Camera Pages
      GoRoute(
        path: '/camera/:type',
        builder: (context, state) => CameraScreen(type: state.pathParameters['type']!),
      ),
      GoRoute(
        path: '/image_crop',
        pageBuilder: (context, state) {
          return NoTransitionPage(child: ImageCropScreen(imgFilePath: state.uri.queryParameters['image_path']!));
          // if (state.uri.queryParameters['set_photo_again'] == 'true') {
          //   return NoTransitionPage(child: ImageCropScreen(imgFilePath: state.uri.queryParameters['image_path']!));
          // }
          // return CustomTransitionPage(
          //   key: state.pageKey,
          //   child: ImageCropScreen(imgFilePath: state.uri.queryParameters['image_path']!),
          //   transitionsBuilder: (context, animation, secondaryAnimation, child) => FadeTransition(opacity: animation, child: child),
          // );
        },
      ),

      /// Editor Routes
      GoRoute(
        path: '/editor',
        builder: (context, state) => const EditorSelectScreen(),
      ),
      GoRoute(
        path: '/hair_editor',
        builder: (context, state) => const BangEditScreen(),
      ),
      GoRoute(
        path: '/edit_result',
        builder: (context, state) {
          if(state.uri.queryParameters['before_img_path']==null){
            return const EditResultScreen();
          } else{
            return EditResultScreen(beforeImgPath: state.uri.queryParameters['before_img_path'],);
          }
        },
      ),

      /// Report Routes
      GoRoute(
        path: '/cheekbone',
        builder: (context, state) => const CheekboneSelectScreen(),
      ),
      GoRoute(
        path: '/chin',
        builder: (context, state) => const ChinSelectScreen(),
      ),
      GoRoute(
        path: '/analysis_report',
        builder: (context, state) => AnalysisReportScreen(reportType: state.uri.queryParameters['report_type']),
        // routes: [
        //   GoRoute(
        //     path: 'analysis_report_detail',
        //     builder: (context, state) => HairPickDetailScreen(),
        //   ),
        // ],
      ),
      GoRoute(
        path: '/report_history',
        builder: (context, state) => const UserFaceHistoryScreen(),
      ),

      /// Etc Page Routes
      GoRoute(
        path: '/review_event',
        builder: (context, state) => const ReviewEventScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (context, state) => const TermsScreen(),
      ),
      GoRoute(
        path: '/private_agreement',
        builder: (context, state) => const PrivateAgreementScreen(),
      ),
      GoRoute(
        path: '/error',
        builder: (context, state) => ErrorScreen(errorText: state.uri.queryParameters['error_text']),
      ),
      GoRoute(
        path: '/image_test',
        builder: (context, state) => const ImageTest(),
      ),
    ],
  );
});

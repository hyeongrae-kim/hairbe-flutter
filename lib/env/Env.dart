import 'package:hairbe_front/main.dart';

enum BuildType { dev, prod, qa }

class Env {
  static Env? _instance;

  static get instance => _instance;

  late BuildType _buildType;

  Env(BuildType buildType) {
    _buildType = buildType;
  }

  String getScheme() {
    if (_buildType == BuildType.dev) {
      return 'http://';
    } else if (_buildType == BuildType.qa) {
      return 'http://';
    } else {
      return 'http://';
    }
  }

  String getHost() {
    if (_buildType == BuildType.dev) {
      return '43.200.123.217:8080';
    } else if (_buildType == BuildType.qa) {
      return '13.124.92.50:8080';
    } else {
      return '13.124.92.50:8080';
    }
  }

  BuildType getType() {
    if (_buildType == BuildType.dev) {
      return BuildType.dev;
    } else if(_buildType == BuildType.qa){
      return BuildType.qa;
    } else {
      return BuildType.prod;
    }
  }

  // String getApiKey() {
  //   if (_buildType == BuildType.dev) {
  //     return '${apikey.dev}';
  //   } else {
  //     return '${apikey.prod}';
  //   }
  // }

  factory Env.newInstance(BuildType buildType) {
    _instance ??= Env(buildType);
    return _instance!;
  }

  void run() {
    main();
  }
}

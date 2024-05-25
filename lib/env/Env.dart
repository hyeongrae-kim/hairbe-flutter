import 'package:hairbe_front/main.dart';

enum BuildType { dev, prod }

class Env {
  static Env? _instance;

  static get instance => _instance;

  late BuildType _buildType;

  Env(BuildType buildType) {
    _buildType = buildType;
  }

  String getScheme() {
    if (_buildType == BuildType.dev) {
      return 'https://';
    } else {
      return 'https://';
    }
  }

  String getHost() {
    if (_buildType == BuildType.dev) {
      return 'dev.hairbe.co.kr:443';
    } else {
      return 'prod.hairbe.co.kr:443';
    }
  }

  BuildType getType() {
    if (_buildType == BuildType.dev) {
      return BuildType.dev;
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

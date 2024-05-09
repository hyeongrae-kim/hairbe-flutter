import 'package:envied/envied.dart';

part 'env.g.dart';

@Envied(path: '.env')
final class Env {
  @EnviedField(varName: 'RC_AOS_KEY', obfuscate: true)
  static String rcAosKey = _Env.rcAosKey;

  @EnviedField(varName: 'RC_IOS_KEY', obfuscate: true)
  static String rcIosKey = _Env.rcIosKey;

  @EnviedField(varName: 'DEV_API_URL', obfuscate: true)
  static String devApiUrl = _Env.devApiUrl;

  @EnviedField(varName: 'QA_API_URL', obfuscate: true)
  static String qaApiUrl = _Env.qaApiUrl;

  @EnviedField(varName: 'PROD_API_URL', obfuscate: true)
  static String prodApiUrl = _Env.prodApiUrl;
}
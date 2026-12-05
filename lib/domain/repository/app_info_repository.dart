abstract interface class AppInfoRepository {
  /// 기기 언어 코드 (예: ko, en)
  String get deviceLnCode;

  bool get isProductionBuild;

  /// 서버 점검 안내 문구. 점검 중이 아니면 REMOTE_CONFIG_SAFE_MSG
  String getServerRepairMessage();

  String getUpdateMessage();

  String getLatestVersion();

  /// 이 버전보다 낮으면 강제 업데이트
  String getMinVersion();

  Future<String> getCurrentVersion();
}

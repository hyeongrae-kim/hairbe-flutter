class RemoteConfigModel {
  final String serverRepairMessage;
  final bool? isForceUpdate;

  RemoteConfigModel({
    required this.serverRepairMessage,
    required this.isForceUpdate,
  });


  RemoteConfigModel copyWith({
    required String? serverRepairMessage,
    required bool? isForceUpdate,
  }) {
    return RemoteConfigModel(
      serverRepairMessage: serverRepairMessage ?? this.serverRepairMessage,
      isForceUpdate: isForceUpdate,
    );
  }
}

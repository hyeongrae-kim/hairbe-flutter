sealed class UserState {
  factory UserState.init(String uuid) = UserInit;
  factory UserState.exist(String uuid) = UserExist;
}

class UserInit implements UserState {
  final String uuid;
  UserInit(this.uuid);
}

class UserExist implements UserState{
  final String uuid;
  UserExist(this.uuid);
}
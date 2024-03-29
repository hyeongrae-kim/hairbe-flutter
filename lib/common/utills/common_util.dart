class CommonUtil {
  static bool stringToBool(String boolStr) {
    String str = boolStr.toLowerCase();
    if(str=='true'){
      return true;
    } else if(str=='false'){
      return false;
    }
    throw Exception('Fail to change string to bool');
  }
}

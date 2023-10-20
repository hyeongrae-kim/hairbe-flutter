import 'package:intl/intl.dart';

String renderStyleName(String code){
  if(code.contains("LENGTH")){
    return Intl.message('reportStyleLength');
  } else if(code.contains("BANG")){
    return Intl.message('reportStyleBangs');
  } else if(code.contains("LAYERED")){
    return Intl.message('reportStyleLayered');
  } else if(code.contains("PERM")){
    return Intl.message('reportStylePerm');
  } else{
    return 'ERROR';
  }
}
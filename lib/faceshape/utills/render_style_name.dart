String renderStyleName(String code){
  if(code.contains("LENGTH")){
    return '기장';
  } else if(code.contains("BANG")){
    return '앞머리';
  } else if(code.contains("LAYERED")){
    return '레이어드';
  } else if(code.contains("PERM")){
    return '펌';
  } else{
    return 'ERROR';
  }
}
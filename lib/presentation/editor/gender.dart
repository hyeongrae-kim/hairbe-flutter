enum Gender {
  man('man', '남자'), women('women', '여자');

  final String genderEn;
  final String genderKo;

  const Gender(this.genderEn, this.genderKo);
}
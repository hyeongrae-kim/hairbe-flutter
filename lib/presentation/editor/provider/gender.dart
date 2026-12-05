enum Gender {
  man('MAN', '남자'), women('WOMAN', '여자');

  final String genderEn;
  final String genderKo;

  const Gender(this.genderEn, this.genderKo);
}
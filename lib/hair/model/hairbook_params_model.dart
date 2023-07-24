class HairBookParamsModel {
  final String? hairLength;
  final String? layered;
  final String? perm;
  final String? bang;

  const HairBookParamsModel({
    this.hairLength,
    this.layered,
    this.perm,
    this.bang,
  });

  HairBookParamsModel copyWith({
    String? hairLength,
    String? layered,
    String? perm,
    String? bang,
  }) {
    return HairBookParamsModel(
      hairLength: hairLength ?? this.hairLength,
      layered: layered ?? this.layered,
      perm: perm ?? this.perm,
      bang: bang ?? this.bang,
    );
  }
}

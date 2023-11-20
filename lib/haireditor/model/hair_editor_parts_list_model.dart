class HairEditorPartsListModel {
  final int length;
  final List<HairEditorPartsImageModel> thumbnailPaths;
  final List<HairEditorPartsImageModel> partsPaths;
  final List<String> category;

  HairEditorPartsListModel({
    required this.length,
    required this.thumbnailPaths,
    required this.partsPaths,
    required this.category,
  });
}

class HairEditorPartsImageModel {
  final String path;
  final String category;

  HairEditorPartsImageModel({
    required this.path,
    required this.category,
  });
}

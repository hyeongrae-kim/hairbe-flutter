import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/common/component/error_dialog.dart';
import 'package:hairbe_front/common/const/colors.dart';
import 'package:hairbe_front/common/layout/default_layout.dart';
import 'package:hairbe_front/haireditor/view/image_crop_screen.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:photo_manager_image_provider/photo_manager_image_provider.dart';

import '../component/permission_dialog.dart';
import '../const/default_values.dart';

class AlbumScreen extends ConsumerStatefulWidget {
  static String get routeName => '/album';

  const AlbumScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends ConsumerState<AlbumScreen> with SingleTickerProviderStateMixin{
  final List<AssetPathEntity> _paths = []; // 모든 파일 정보
  late List<AssetEntity> _images; // 앨범의 이미지 목록
  final List<AssetEntity> _previews = []; // 앨범별 미리보기 사진
  int _currentPage = 0; // 현재 페이지
  late AssetPathEntity _currentAlbum; // 드롭다운 선택된 앨범

  bool _isAlbumList = false;

  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  int _selectedIdx = -1;

  Future<void> initAlbumList() async {
    final assetPathList = await PhotoManager.getAssetPathList(
      type: RequestType.image,
    );

    /// 사진 없는 빈 앨범 걸러내고, 앨범 별 미리보기 사진 저장
    for (final asset in assetPathList) {
      final int count = await asset.assetCountAsync;
      if (count != 0) {
        _paths.add(asset);
        final List<AssetEntity> firstImage = await asset.getAssetListPaged(page: 0, size: 1);
        _previews.add(firstImage[0]);
      }
    }

    if (_paths.isNotEmpty) await getPhotos(_paths[0], albumChange: true);
  }

  Future<void> getPhotos(
    AssetPathEntity album, {
    bool albumChange = false,
  }) async {
    _currentAlbum = album;
    albumChange ? _currentPage = 0 : _currentPage++;

    /// image 20개씩 불러오기
    final loadImages = await album.getAssetListPaged(page: _currentPage, size: 20);

    // final loadImages = await album.getAssetListRange(start: _currentPage, end: _currentPage+);

    /// 앨범의 첫 페이지의 첫번째 항목에는 카메라 버튼을 넣어줘야 한다.
    if (_currentPage == 0) {
      const dummy = AssetEntity(id: 'camera', typeInt: 0, width: 0, height: 0);
      loadImages.insert(0, dummy);
    }

    setState(() {
      if (albumChange) {
        _images = loadImages;
      } else {
        _images.addAll(loadImages);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    initAlbumList();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0.0, -1.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.ease,
    ));
  }

  @override
  void dispose() {
    super.dispose();
    _controller.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    return NotificationListener(
      onNotification: (ScrollNotification scroll) {
        // scroll.metrics.pixels -> 현재 스크롤 위치
        // scroll.metrics.maxScrollExtent -> 스크롤 최대 위치
        // scrollPosition -> 스크롤 끝까지 = 1, 현재위치와 최대위치의 비율로 현재 어느정도 와있는지 알 수 있음
        // 스크롤이 70%정도 되었으면 다음 페이지의 이미지 불러오기

        final scrollPosition = scroll.metrics.pixels / scroll.metrics.maxScrollExtent;
        if (scrollPosition > 0.7) getPhotos(_currentAlbum);

        return false;
      },
      child: DefaultLayout(
        appbar: _appBar(),
        child: _paths.isEmpty
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : Stack(
                children: [
                  GridView(
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
                    children: _images.map((AssetEntity e) {
                      if (e.id == 'camera') {
                        return _cameraButton();
                      } else {
                        return _gridPhotoItem(e, _images.indexOf(e) + 1, (screenW - 4) / 3);
                      }
                    }).toList(),
                  ),
                    SlideTransition(
                      position: _offsetAnimation,
                      child: _dropDownAlbumListView(),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _dropDownAlbumListView() {
    return Container(
      color: Colors.white,
      child: ListView.separated(
        itemBuilder: (_, index) {
          return GestureDetector(
            onTap: () {
              // if(_currentAlbum.name!=_paths[index].name){
              //   getPhotos(_paths[index], albumChange: true);
              // }
              _controller.reverse();
              setState(() {
                _currentAlbum = _paths[index];
                _isAlbumList = false;
              });
              getPhotos(_paths[index], albumChange: true);
            },
            child: Padding(
              padding: index == 0
                  ? const EdgeInsets.only(
                      top: 8.0,
                      left: 12.0,
                      right: 12.0,
                    )
                  : const EdgeInsets.symmetric(horizontal: 12.0),
              child: Container(
                color: Colors.white,
                width: MediaQuery.of(context).size.width,
                child: Row(
                  children: [
                    AssetEntityImage(
                      _previews[index],
                      isOriginal: false,
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    Text(
                      _paths[index].name,
                      style: const TextStyle(
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
        separatorBuilder: (_, index) {
          return Padding(
            padding: const EdgeInsets.only(left: 12.0),
            child: Divider(
              thickness: 0.8,
              color: Colors.black.withOpacity(0.15),
            ),
          );
        },
        itemCount: _paths.length,
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(
          color: Colors.black.withOpacity(0.3),
          height: 0.5,
        ),
      ),
      leading: IconButton(
        color: Colors.white,
        icon: const Icon(
          Icons.arrow_back_ios_outlined,
          color: Colors.black,
        ),
        iconSize: 24.0,
        onPressed: () {
          context.pop();
        },
      ),
      title: _paths.isEmpty
          ? null
          : GestureDetector(
              onPanEnd: (details) {
                if(_isAlbumList){
                  _controller.reverse();
                } else {
                  _controller.forward();
                }
                setState(() {
                  _isAlbumList = !_isAlbumList;
                });
              },
              child: FittedBox(
                // 가운데 정렬 해결하기 위해 FittedBox 사용
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currentAlbum.name,
                      style: const TextStyle(
                        fontSize: 17.0,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                    Icon(
                      _isAlbumList ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                      color: Colors.black,
                      size: 24.0,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _gridPhotoItem(AssetEntity e, int idx, double size) {
    return GestureDetector(
      onTap: () async{
        if(_selectedIdx!=-1) return;
        setState(() {
          _selectedIdx = idx;
        });
        try {
          File? imageFile = await e.file;
          if(imageFile==null){
            if(context.mounted) showErrorDialog(context, Intl.message('errorMsgImageLoading'));
          } else{
            // final tempDir = await ref.read(tempDirProvider);
            // final String imgPath = '${tempDir.path}/$EDITOR_IMAGE_DIR_NAME/$EDITOR_CROP_IAMGE_NAME.jpeg';
            // if(!Directory('${tempDir.path}/$EDITOR_IMAGE_DIR_NAME').existsSync()){
            //   await Directory('${tempDir.path}/$EDITOR_IMAGE_DIR_NAME').create();
            // }
            // final cmd = img.Command()
            //   ..decodeImageFile(imageFile.path)
            //   ..bakeOrientation()
            //   ..writeToFile(imgPath);
            // imageCache.clear();
            // await cmd.executeThread();

            if(context.mounted) context.push(Uri(path: ImageCropScreen.routeName, queryParameters: {'image_path': imageFile.path}).toString());
          }
          setState(() {
            _selectedIdx = -1;
          });
        } catch(e){
          showErrorDialog(context, Intl.message('errorMsgStorage'),);
          setState(() {
            _selectedIdx = -1;
          });
        }
      },
      child: Padding(
        padding: idx % 3 == 0
            ? const EdgeInsets.only(
                left: 1.0,
                bottom: 2.0,
              )
            : (idx - 1) % 3 == 0
                ? const EdgeInsets.only(
                    right: 1.0,
                    bottom: 2.0,
                  )
                : const EdgeInsets.only(
                    right: 1.0,
                    left: 1.0,
                    bottom: 2.0,
                  ),
        child: Stack(
          children: [
            AssetEntityImage(
              e,
              isOriginal: false,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
            if(_selectedIdx==idx)
              Container(
                color: Colors.black.withOpacity(0.5),
                child: const Center(child: CircularProgressIndicator(backgroundColor: Colors.white, color: PRIMARY_BLUE,)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _cameraButton() {
    return GestureDetector(
      onTap: () async {
        var checkStatus = await Permission.camera.status;
        if (checkStatus.isDenied) {
          await [Permission.camera].request();
          bool isCameraAccepted = await Permission.camera.isGranted;
          if (isCameraAccepted) {
            if (context.mounted) context.push('/camera/$CAMERA_TYPE_EDITOR');
          } else {
            if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
          }
        } else if (checkStatus.isPermanentlyDenied) {
          if (context.mounted) showPermissionDialog(context, Intl.message('cameraAccessRightsDesc'));
        } else {
          if (context.mounted) context.push('/camera/$CAMERA_TYPE_EDITOR');
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(
          bottom: 2.0,
          right: 1.0,
        ),
        child: Container(
          color: Colors.grey.withOpacity(0.5),
          child: const Icon(
            Icons.camera_alt_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/domain/model/editor_request_result_model.dart';
import 'package:hairbe_front/presentation/editor/editor_result_provider.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';

class EditorResultPhotoScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor_result_photo';

  const EditorResultPhotoScreen({super.key});

  @override
  ConsumerState<EditorResultPhotoScreen> createState() => _EditorResultPhotoScreenState();
}

class _EditorResultPhotoScreenState extends ConsumerState<EditorResultPhotoScreen> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  late TabController _controller;
  /// Todo: 추후 갯수 맞게 수정
  List<GlobalKey> typeGlobalKeys = List<GlobalKey>.generate(10, (index) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _controller = TabController(length: ref.read(editorResultProvider).resultImages!.length, vsync: this);
    _controller.addListener(tabListener);
  }

  @override
  void dispose() {
    _controller.removeListener(tabListener);
    super.dispose();
  }

  void tabListener() {
    setState(() {
      _currentIndex = _controller.index;
      Scrollable.ensureVisible(typeGlobalKeys[_currentIndex].currentContext!,
          alignment: 0.5, duration: const Duration(milliseconds: 350));
    });
  }

  @override
  Widget build(BuildContext context) {
    final editorResultState = ref.watch(editorResultProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _appBar(),
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                _image(editorResultState.resultImages!),
                const SizedBox(height: 20.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      editorResultState.resultImages![_currentIndex].displayName,
                      style: const TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20.0),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height / 8.5 + 20 + 10, // image Height + Spacer Height + Text Height
                child: _imageList(editorResultState.resultImages!),
              ),
            ),
          ),
        ],
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      backgroundColor: Colors.black,
      leading: IconButton(
        onPressed: () {
          context.pop();
        },
        icon: const Icon(
          Icons.close,
          size: 24.0,
          color: Colors.white,
        ),
      ),
      actions: [
        IconButton(
          onPressed: () {
            context.pop();
          },
          icon: const Icon(
            Icons.save_alt_rounded,
            size: 24.0,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _image(List<EditorRequestResultModel> images) {
    final screenH = MediaQuery.sizeOf(context).height;

    return SizedBox(
      height: screenH/5*3,
      child: TabBarView(
        controller: _controller,
        children: List.generate(images.length, (index) {
          return Image.network(images[index].imgUrl, height: screenH/5*3,
            fit: BoxFit.fitHeight,);
        }),
      ),
    );
  }


  Widget _imageList(List<EditorRequestResultModel> images) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: images.length,
      itemBuilder: (context, index) {
        final imgHeight = MediaQuery.sizeOf(context).height / 8.5;
        return GestureDetector(
          key: typeGlobalKeys[index],
          onTap: () {
            setState(() {
              _currentIndex = index;
              _controller.animateTo(_currentIndex);
            });
            Scrollable.ensureVisible(typeGlobalKeys[index].currentContext!,
                alignment: 0.5, duration: const Duration(milliseconds: 350));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                // width: imgWidth,
                height: imgHeight,
                child: ClipRRect(
                  borderRadius: HbRound.borderRadiusM,
                  child: Image.network(
                    images[index].imgUrl,
                    fit: BoxFit.fitHeight,
                  ),
                ),
              ),
              const SizedBox(height: 10.0),
              SizedBox(
                // width: imgWidth,
                height: 20.0,
                child: Text(
                  images[index].displayName,
                  style: const TextStyle(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
            ],
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(width: 10.0);
      },
    );
  }
}

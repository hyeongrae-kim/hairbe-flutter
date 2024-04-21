import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';

class EditorResultPhotoScreen extends ConsumerStatefulWidget {
  static String get routeName => '/editor_result_photo';

  const EditorResultPhotoScreen({super.key});

  @override
  ConsumerState<EditorResultPhotoScreen> createState() => _EditorResultPhotoScreenState();
}

class _EditorResultPhotoScreenState extends ConsumerState<EditorResultPhotoScreen> {
  final String sampleAssetImg = 'asset/img/home_editor2-1.png';
  final List<String> imageList = List.generate(10, (index) => 'asset/img/home_editor2-1.png');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: _appBar(),
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                _image(),
                const SizedBox(height: 20.0),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'C컬펌',
                      style: TextStyle(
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
          // SliverFillRemaining(
          //   // hasScrollBody: false,
          //   child: Column(
          //     children: [
          //       Expanded(
          //         child: Container(
          //           color: Colors.yellow,
          //           child: PageView.builder(
          //             itemCount: imageList.length,
          //             itemBuilder: (context, index) {
          //               return Image.asset(
          //                 imageList[index],
          //                 fit: BoxFit.contain,
          //               );
          //             },
          //           ),
          //         ),
          //       ),
          //       SizedBox(height: 20),
          //       Text(
          //         'C컬펌',
          //         style: TextStyle(
          //           fontSize: 18.0,
          //           fontWeight: FontWeight.w600,
          //           color: Colors.white,
          //         ),
          //       ),
          //       SizedBox(height: 20),
          //     ],
          //   ),
          // ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 20.0),
              child: SizedBox(
                height: MediaQuery.sizeOf(context).height / 8.5 + 20 + 10, // image Height + Spacer Height + Text Height
                child: _imageList(),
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

  Widget _image() {
    final screenW = MediaQuery.sizeOf(context).width;
    final List<String> imageList = List.generate(10, (index) => sampleAssetImg);

    return Image.asset(
      sampleAssetImg,
      width: screenW,
      fit: BoxFit.fitWidth,
    );
  }

  Widget _imageList() {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: 10,
      itemBuilder: (context, index) {
        // final imgWidth = MediaQuery.sizeOf(context).width / 4.5;
        final imgHeight = MediaQuery.sizeOf(context).height / 8.5;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              // width: imgWidth,
              height: imgHeight,
              child: ClipRRect(
                borderRadius: HbRound.borderRadiusM,
                child: Image.asset(
                  sampleAssetImg,
                  // fit: BoxFit.fitWidth,
                  fit: BoxFit.fitHeight,
                ),
              ),
            ),
            const SizedBox(height: 10.0),
            const SizedBox(
              // width: imgWidth,
              height: 20.0,
              child: Text(
                'Sample',
                style: TextStyle(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
                textAlign: TextAlign.left,
              ),
            ),
          ],
        );
      },
      separatorBuilder: (BuildContext context, int index) {
        return const SizedBox(width: 10.0);
      },
    );
  }
}

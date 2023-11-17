import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hairbe_front/haireditor/provider/hair_editor_bald_state_provider.dart';
import 'package:intl/intl.dart';

class DeleteHairButton extends ConsumerWidget {
  const DeleteHairButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isBald = ref.watch(hairEditorBaldViewProvider);
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            Stack(
              children: [
                SvgPicture.asset(
                  'asset/icons/ic_blackface.svg',
                  width: 36.0,
                  height: 36.0,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.screen),
                ),
                Positioned(
                  top: 11.0,
                  left: isBald ? 8.2 : 10.0,
                  child: Text(
                    isBald ? 'OFF' : 'ON',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 8.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5.0),
            Text(
              Intl.message('deleteHairButton'),
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 10.0,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
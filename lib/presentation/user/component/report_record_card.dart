import 'package:flutter/material.dart';
import 'package:hairbe_front/domain/model/faceshape/face_shape_report_history_model.dart';
import 'package:hairbe_front/presentation/ui/color/hb_color.dart';
import 'package:hairbe_front/presentation/ui/size/hb_round.dart';

class ReportRecordCard extends StatelessWidget {
  final FaceShapeReportHistoryModel faceShapeReportHistoryModel;

  const ReportRecordCard({
    required this.faceShapeReportHistoryModel,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    String? imgUrl = faceShapeReportHistoryModel.imgUrl;
    String title = faceShapeReportHistoryModel.title;

    return GestureDetector(
      onTap: (){
        /// Todo: report 페이지 이동
      },
      child: Container(
        decoration: BoxDecoration(
          color: HbColor.skeletonGrey,
          borderRadius: HbRound.borderRadiusM,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (imgUrl != null)
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: ClipRRect(
                        borderRadius: HbRound.borderRadiusS,
                        child: Image.asset(
                          'asset/img/report_faceshape_img/$imgUrl',
                          fit: BoxFit.fitHeight,
                        ),
                      ),
                    ),
                  if (imgUrl == null)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: HbRound.borderRadiusS,
                      ),
                      width: 44,
                      height: 44,
                    ),
                  const SizedBox(width: 15.0),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 15.0,
                color: Colors.black,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

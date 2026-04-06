import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/domain/models/history.dart';
import 'package:skin_scope/domain/models/user.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skin_scope/utils/common_themes.dart';
import '../../../../config/colors.dart';
import '../../../../config/skin_class_labels.dart';
import '../../../../config/strings.dart';
import '../../../../config/theme/gen/assets.gen.dart';
import '../../../../domain/models/processing_result.dart';
import '../../../../routes/app_router.dart';
import '../../../../utils/app_methods.dart';
import '../../../../utils/shared_prefrences_helper.dart';
import '../../../sharedWidgets/confirmation_dialog.dart';
import '../bloc/history_bloc.dart';

class HistoryItemWidget extends StatelessWidget {
  final HistoryModel model;
  final User userData;

  const HistoryItemWidget({
    super.key,
    required this.model,
    required this.userData,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArabic = context.locale.languageCode == 'ar';
    final classTitle = localizedSkinClassName(
      model.primaryDetectionLabel,
      isArabic: isArabic,
    );
    final isHealthy = model.isHealthy == '1';
    final statusColor = isHealthy ? const Color(0xFF2E7D32) : const Color(0xFFC62828);
    final statusBg = isHealthy ? const Color(0xFFE8F5E9) : const Color(0xFFFFEBEE);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Material(
        elevation: 3,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            final lngID = await getLangId();
            if (!context.mounted) return;
            final resultModel = ProcessingResultModel(
              status: model.isHealthy,
              processed_image_url: model.imagePath,
              statusReport: lngID == 1 ? model.reportText : model.reportTextEng,
              historyId: model.id,
              existingRating: model.rating,
            );
            context.pushRoute(DiagnoseResultRoute(resultModel: resultModel));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor.withOpacity(0.25)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isHealthy ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                            size: 16,
                            color: statusColor,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            getBannerText(model,classTitle),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),

                    Material(
                      color: failedColor.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () async {
                          _showDeleteDialog(context);
                          // final confirmed = await showDialog<bool>(
                          //   context: context,
                          //   builder: (ctx) => AlertDialog(
                          //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          //     title: Text(Strings.deleteHistoryTitle.tr()),
                          //     content: Text(Strings.deleteHistoryConfirm.tr()),
                          //     actions: [
                          //       TextButton(
                          //         onPressed: () => Navigator.of(ctx).pop(false),
                          //         child: Text(Strings.cancel.tr()),
                          //       ),
                          //       FilledButton(
                          //         onPressed: () => Navigator.of(ctx).pop(true),
                          //         child: Text(Strings.confirm.tr()),
                          //       ),
                          //     ],
                          //   ),
                          // );
                          // if (confirmed == true && context.mounted) {
                          //   BlocProvider.of<HistoryBloc>(context).add(
                          //     DeleteHistoryItemEvent(
                          //       userId: userData.userId,
                          //       historyId: model.id!,
                          //     ),
                          //   );
                          // }
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(Icons.delete_outline_rounded, size: 22, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),


              // image
              Padding(
                padding: const EdgeInsets.all(12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Container(
                      color: colorPrimaryDark.withOpacity(0.35),
                      child: Image.network(
                        AppMethods.resolveMediaImageUrl(model.imagePath),
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          );
                        },
                        errorBuilder: (context, exception, stackTrace) {
                          return Image.asset(
                            ProjectAssets.img.logo.path,
                            fit: BoxFit.contain,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // date
              Padding(
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [


                      Icon(Icons.calendar_today_outlined, size: 16, color: textColor2),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(model.date ?? '', style: cairoRegular.copyWith(fontSize: Dimensions.mediumText, color: Colors.black87,),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      const SizedBox(width: 5),

                      if (model.time != null && model.time!.isNotEmpty)
                        Text(model.time!, style: cairoRegular.copyWith(fontSize: Dimensions.mediumText, color: textColor2,))
                      else const SizedBox(height: 4),

                    ],
                  ),
                )

            ],
          ),
        ),
      ),
    );
  }

  _showDeleteDialog(BuildContext context){

    showDialog(
      context: context,
      builder: (ctx) {
        return
          ConfirmationDialog(
            title: Strings.deleteHistoryTitle.tr(),
            hint: Strings.deleteHistoryConfirm.tr(),
            icon: Icons.delete_outline_rounded,
            confirmText: Strings.confirm.tr(),
            iconColor: Colors.red.shade600,
            onConfirmClick: () {

              if (context.mounted) {
                BlocProvider.of<HistoryBloc>(context).add(
                  DeleteHistoryItemEvent(
                    userId: userData.userId,
                    historyId: model.id!,
                  ),
                );
              }
            }
            );
      },
    );
  }



  String getBannerText(HistoryModel model, String? classTitle) {
    return model.isHealthy == '1' ? Strings.healthy.tr() : classTitle ?? Strings.inflamed.tr();
    // return model.isHealthy == '1' ? Strings.healthy.tr() : Strings.inflamed.tr();
  }
}

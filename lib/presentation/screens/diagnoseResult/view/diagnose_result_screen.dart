import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/domain/models/processing_result.dart';
import 'package:skin_scope/domain/repository/app_repository.dart';
import 'package:skin_scope/presentation/screens/diagnoseResult/widgets/report_rating_dialog.dart';
import 'package:skin_scope/presentation/screens/diagnosesHistory/bloc/history_bloc.dart';
import 'package:skin_scope/presentation/sharedWidgets/app_texts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:skin_scope/utils/app_methods.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import '../../../../config/colors.dart';
import '../../../../config/strings.dart';
import '../../../../utils/common_themes.dart';
import '../../../sharedWidgets/confirmation_dialog.dart';
import '../../../sharedWidgets/main_button.dart';

@RoutePage()
class DiagnoseResultScreen extends StatefulWidget {
  final ProcessingResultModel? resultModel;

  const DiagnoseResultScreen({super.key, this.resultModel});

  @override
  DiagnoseResultScreenState createState() => DiagnoseResultScreenState();
}

class DiagnoseResultScreenState extends State<DiagnoseResultScreen> {
  bool _pendingDelete = false;
  bool _deleteInProgress = false;

  bool get _canRate {
    final id = widget.resultModel?.historyId;
    return id != null && id.isNotEmpty && widget.resultModel?.existingRating == null;
  }

  String? get _historyHeroTag {
    final id = widget.resultModel?.historyId;
    if (id == null || id.isEmpty) return null;
    return 'history_diagnose_img_$id';
  }

  Future<void> _onDeletePressed() async {
    final m = widget.resultModel;
    final historyId = m?.historyId;
    if (historyId == null || historyId.isEmpty) return;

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
    // if (confirmed != true || !mounted) return;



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




                final user = getUser();
                if (user?.userId == null || user!.userId.isEmpty) return;

                setState(() {
                  _pendingDelete = true;
                  _deleteInProgress = true;
                });

                if (!mounted) return;
                context.read<HistoryBloc>().add(
                  DeleteHistoryItemEvent(userId: user.userId, historyId: historyId),
                );

              },);
        },
      );


  }

  Future<void> _showRatingDialog(AppRepository repository, ThemeData theme) async {
    final m = widget.resultModel;
    if (m?.historyId == null || m!.historyId!.isEmpty) return;
    final initial = (m.existingRating != null && m.existingRating! >= 0 && m.existingRating! <= 5)
        ? m.existingRating!
        : 0.0;
    final saved = await showDialog<double>(
      context: context,
      builder: (ctx) => ReportRatingDialog(
        theme: theme,
        repository: repository,
        historyId: m.historyId!,
        initialRating: initial,
        existingRatingHint: m.existingRating,
      ),
    );
    if (saved != null && mounted) {
      setState(() {
        m.existingRating = saved;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HistoryBloc, HistoryState>(
      listener: (context, state) {
        if (state is DeleteHistoryITemSuccess && _pendingDelete) {
          _pendingDelete = false;
          if (mounted) {
            setState(() => _deleteInProgress = false);
            context.router.maybePop();
          }
        }
        if (state is IsDataError && _pendingDelete) {
          _pendingDelete = false;
          if (mounted) {
            setState(() => _deleteInProgress = false);
            AppMethods.showMySnackBar(context, Text(state.error));
          }
        }
      },
      child: Scaffold(
        backgroundColor: statusBarColor,
        appBar: AppBar(
          backgroundColor: statusBarColor,
          surfaceTintColor: Colors.transparent,
          title: Text(Strings.result.tr()),
          actions: [
            if (widget.resultModel?.historyId != null &&
                widget.resultModel!.historyId!.isNotEmpty)
              IconButton(
                onPressed: _deleteInProgress ? null : _onDeletePressed,
                icon: const Icon(Icons.delete_outline_rounded),
                tooltip: Strings.deleteHistoryTitle.tr(),
              ),
          ],
        ),
        body: Stack(
          children: [
            Container(
              width: double.infinity,
              decoration: BoxDecoration(gradient: getScreenGradient()),
              child: SafeArea(
                child: widget.resultModel == null
                    ? noDataWidget()
                    : Column(
                        children: [
                          Expanded(
                            child: CustomScrollView(
                              physics: const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics(),
                              ),
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 0),
                                  sliver: SliverToBoxAdapter(
                                    child: _ResultImageCard(
                                      imageUrl: AppMethods.resolveMediaImageUrl(
                                        widget.resultModel!.processed_image_url,
                                      ),
                                      heroTag: _historyHeroTag,
                                    ),
                                  ),
                                ),
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
                                  sliver: SliverToBoxAdapter(
                                    child: _reportCard(
                                      widget.resultModel?.statusReport ?? '',
                                      _canRate,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (_deleteInProgress)
              Positioned.fill(
                child: AbsorbPointer(
                  child: Container(
                    color: Colors.black26,
                    alignment: Alignment.center,
                    child: const CircularProgressIndicator(),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget noDataWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: MainButton(
          text: Strings.ok.tr(),
          onTap: () => AutoRouter.of(context).back(),
        ),
      ),
    );
  }

  Widget _reportCard(String reportText, bool canRate) {
    return Material(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Icon(Icons.article_outlined, color: colorGrey.withOpacity(0.85), size: 26),
                const SizedBox(width: 5),
                Expanded(flex: 3, child: Text(Strings.report.tr(), style: cairoBold.copyWith(color: Colors.black87))),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      if (!canRate)
                        Padding(
                          padding: const EdgeInsets.only(top: 2, bottom: 4),
                          child: Text(
                            Strings.previousRating.tr(),
                            style: cairoRegular.copyWith(fontSize: 12, color: Colors.grey.shade700),
                          ),
                        ),
                      InkWell(
                        onTap: () => canRate ? _showRatingDialog(GetIt.instance<AppRepository>(), Theme.of(context)) : null,
                        child: Material(
                          elevation: 2,
                          shadowColor: Colors.black12,
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: !canRate && widget.resultModel?.existingRating != null
                                  ? [
                                      Icon(Icons.star_rounded, color: colorBlueLight.withOpacity(0.85), size: 26),
                                      const SizedBox(width: 10),
                                      Text(
                                        widget.resultModel!.existingRating!.toStringAsFixed(1),
                                        style: cairoMedium.copyWith(color: Colors.black87),
                                      ),
                                    ]
                                  : [
                                      Icon(Icons.star_rounded, color: colorBlueLight.withOpacity(0.85), size: 26),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          Strings.rateThisResult.tr(),
                                          style: cairoMedium.copyWith(color: Colors.black87),
                                        ),
                                      ),
                                    ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.42),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: AppText(
                  text: reportText,
                  size: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultImageCard extends StatelessWidget {
  final String imageUrl;
  final String? heroTag;

  const _ResultImageCard({required this.imageUrl, this.heroTag});

  @override
  Widget build(BuildContext context) {
    Widget image = Image.network(
      imageUrl,
      fit: BoxFit.cover,
      width: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: colorPrimaryDark.withOpacity(0.2),
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey.shade200,
        child: const Center(
          child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
        ),
      ),
    );

    if (heroTag != null && heroTag!.isNotEmpty) {
      image = Hero(tag: heroTag!, child: image);
    }

    return Material(
      elevation: 4,
      shadowColor: Colors.black26,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: AspectRatio(
        aspectRatio: 4 / 3,
        child: image,
      ),
    );
  }
}

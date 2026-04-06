import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../config/app_dimensions.dart';
import '../../../../config/colors.dart';
import '../../../../config/strings.dart';
import '../../../../config/theme/gen/assets.gen.dart';
import '../../../../domain/models/health_tip.dart';
import '../../../../utils/common_themes.dart';
import '../../../sharedWidgets/app_network_image.dart';

@RoutePage()
class TipDetailsScreen extends StatelessWidget {
  const TipDetailsScreen({
    super.key,
    required this.tip,
  });

  final HealthTip tip;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: statusBarColor,
      appBar: AppBar(
        backgroundColor: statusBarColor,
        surfaceTintColor: Colors.transparent,
        title: Text(Strings.details.tr()),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              alignment: Alignment.center,
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(gradient: getScreenGradient()),
            ),


            Container(
              alignment: Alignment.center,
              width: double.infinity,
              child: _pageBody(context),
            ),

          ],
        ),
      ),
    );
  }

  Widget _pageBody(BuildContext context) {
    final items = tip.body.where((e) => e.hasContent).toList();
    final imageH = Dimensions.getHeight(context, 35);
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final cacheW = (MediaQuery.sizeOf(context).width * dpr).round();
    final cacheH = (imageH * dpr).round();

    return ListView(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            // color: Theme.of(context).cardColor.withOpacity(0.4),
            // boxShadow: [
            //   BoxShadow(
            //     color: Colors.black.withOpacity(0.05),
            //     blurRadius: 8,
            //     offset: const Offset(0, 2),
            //   ),
            // ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tip.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.spa_outlined, size: 14, color: Colors.grey.shade600),
                  const SizedBox(width: 4),
                  Text(
                    Strings.healthTips.tr(),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),
        ),

        Hero(
          tag: tip.heroImageTag,
          child: Material(
            type: MaterialType.transparency,
            child:

            Container(
              width: double.infinity,
              height: imageH,
              decoration: BoxDecoration(
                // color: Theme.of(context).cardColor.withOpacity(0.4),
                // boxShadow: [
                //   BoxShadow(
                //     color: Colors.black.withOpacity(0.05),
                //     blurRadius: 8,
                //     offset: const Offset(0, 2),
                //   ),
                // ],
              ),
              child: tip.imageSource == HealthTipImageSource.network
                  ? AppNetworkImage(
                      url: tip.image,
                      placeholderAssetPath: ProjectAssets.img.logo.path,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      cacheWidth: cacheW,
                      cacheHeight: cacheH,
                      slowLoadingShimmer: true,
                    )
                  : (tip.image.trim().isEmpty
                      ? Image.asset(
                          ProjectAssets.img.logo.path,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                        )
                      : Image.asset(
                          tip.image,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Image.asset(
                            ProjectAssets.img.logo.path,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity,
                          ),
                        )),
            ),
          ),
        ),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            // color: Theme.of(context).cardColor.withOpacity(0.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.005),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: items.isEmpty
              ? const SizedBox.shrink()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < items.length; i++) _bodyBlock(context, items[i], i),
                  ],
                ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _bodyBlock(BuildContext context, HealthTipBodyItem item, int index) {
    final st = item.subTitle?.trim();
    final desc = item.description?.trim();
    final hasTitle = st != null && st.isNotEmpty;
    final hasDesc = desc != null && desc.isNotEmpty;

    return Padding(
      padding: EdgeInsets.only(top: index > 0 ? 20 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasTitle)
            Text(
              st!,
              style: cairoBold.copyWith(
                fontSize: 18,
                height: 1.35,
                color: Colors.black87,
              ),
            ),
          if (hasTitle && hasDesc) const SizedBox(height: 8),
          if (hasDesc)
            Text(
              desc!,
              style: const TextStyle(
                fontSize: 16,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
        ],
      ),
    );
  }
}

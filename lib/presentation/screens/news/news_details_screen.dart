import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/domain/models/article_model.dart';
import 'package:skin_scope/presentation/sharedWidgets/app_texts.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../config/app_dimensions.dart';
import '../../../../config/colors.dart';
import '../../../../config/strings.dart';
import '../../../config/theme/gen/assets.gen.dart';
import '../../../utils/app_methods.dart';
import '../../../utils/common_themes.dart';
import '../../sharedWidgets/app_network_image.dart';



@RoutePage()
class NewsDetailsScreen extends StatefulWidget {
  final ArticleModel? model;
  const NewsDetailsScreen({super.key, this.model});

  @override
  NewsDetailsScreenState createState() => NewsDetailsScreenState();
}

class NewsDetailsScreenState extends State<NewsDetailsScreen> with SingleTickerProviderStateMixin {

   SharedPreferences preferences = GetIt.instance();


  @override
  void initState()  {
    super.initState();
 
  }



  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
          appBar: AppBar(
            backgroundColor: statusBarColor,
            title: Text( Strings.details.tr()),),
          body:
          SafeArea(
              child:
              Stack(
                children: [
                  Container(
                      alignment: Alignment.center,
                      width: double.infinity,
                      decoration:  BoxDecoration(gradient: getScreenGradient()),

                      child: _pageBody()
                  ),
                ],
              )
        )
      );

  }




  _pageBody(){
    if (widget.model == null) {
      return Center(
        child: AppText(text: Strings.noData.tr(), size: 16, color: Colors.grey),
      );
    }

    return ListView(
      children: [
        // Title Section with Metadata
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor.withOpacity(0.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.model!.title ?? '',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 12),
              // Metadata row
              Row(
                children: [
                  if (widget.model!.publishedAt != null) ...[
                    Icon(Icons.access_time, size: 14, color: Colors.grey.shade600),
                    const SizedBox(width: 4),
                    Text(
                      AppMethods.formatArticleDate(widget.model!.publishedAt, context),
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                  ],
                  if (widget.model!.publishedAt != null && widget.model!.sourceName != null)
                    SizedBox(width: 16),
                  if (widget.model!.sourceName != null) ...[
                    Icon(Icons.article, size: 14, color: Colors.grey.shade600),
                    SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        widget.model!.sourceName!,
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),

        // Hero Image
        Hero(
          tag: widget.model!.heroTag,
          child: Container(
            width: double.infinity,
            height: Dimensions.getHeight(context, 35),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor.withOpacity(0.4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: AppNetworkImage(
              url: widget.model!.imgUrl,
              placeholderAssetPath: ProjectAssets.img.logo.path,
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: (MediaQuery.of(context).size.width * MediaQuery.of(context).devicePixelRatio).round(),
              cacheHeight: (Dimensions.getHeight(context, 35) * MediaQuery.of(context).devicePixelRatio).round(),
            ),
          ),
        ),

        // Content Section
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor.withOpacity(0.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            widget.model!.displayBody,
            style: TextStyle(
              fontSize: 16,
              height: 1.6,
              color: Colors.black87,
            ),
          ),
        ),

        // Read Full Article Button (if URL exists)
        if (widget.model!.url != null && widget.model!.url!.trim().isNotEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: ElevatedButton.icon(
              onPressed: () => _launchURL(widget.model!.url!),
              icon: Icon(Icons.open_in_new, size: 18),
              label: Text(Strings.readFullArticle.tr()),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                backgroundColor: colorPrimaryButton,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
            ),
          ),

        SizedBox(height: 20),
      ],
    );
  }

  Future<void> _launchURL(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

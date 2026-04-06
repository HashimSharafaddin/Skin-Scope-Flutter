import 'dart:math';

import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/data/network/utils/api_callBack.dart';
import 'package:skin_scope/data/network/utils/request_body.dart';
import 'package:skin_scope/domain/models/history.dart';
import 'package:skin_scope/domain/models/processing_result.dart';
import 'package:skin_scope/domain/models/user.dart';
import 'package:skin_scope/domain/repository/app_repository.dart';
import 'package:skin_scope/domain/request/main_request.dart';
import 'package:skin_scope/domain/response/history_list_response.dart';
import 'package:skin_scope/presentation/sharedWidgets/app_texts.dart';
import 'package:skin_scope/presentation/sharedWidgets/main_button.dart';
import 'package:skin_scope/routes/app_router.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../config/app_dimensions.dart';
import '../../../../config/colors.dart';
import '../../../../config/skin_class_labels.dart';
import '../../../../config/strings.dart';
import '../../../../config/theme/gen/assets.gen.dart';
import '../../../../domain/models/article_model.dart';
import '../../../../domain/models/health_tip.dart';
import '../../../../injection_container.dart' as di;
import '../../../../utils/app_methods.dart';
import '../../../../utils/common_themes.dart';
import '../../../../utils/health_tips_loader.dart';
import '../../../sharedWidgets/app_network_image.dart';
import '../../../sharedWidgets/shimmer.dart';
import '../../main/bloc/main_bloc.dart';
import '../../tipDetails/widgets/tip_image.dart';


@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {

   SharedPreferences preferences = GetIt.instance();
   User? userDataModel;

  bool _tipsInit = false;
  bool _tipsReady = false;
  List<HealthTip> _randomTips = [];

  bool _homeHistoryInit = false;
  bool _homeHistoryLoading = false;
  List<HistoryModel> _homeHistory = [];

  @override
  void initState()  {
    super.initState();
    userDataModel = getUser();
    BlocProvider.of<MainBloc>(context).add(const LoadArticlesEvent());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_tipsInit) {
      _tipsInit = true;
      _loadRandomTips();
    }
    if (!_homeHistoryInit) {
      _homeHistoryInit = true;
      _loadHomeHistory();
    }
  }

  Future<void> _loadHomeHistory() async {
    final user = getUser();
    if (user?.userId == null || user!.userId.isEmpty) {
      if (mounted) setState(() => _homeHistoryLoading = false);
      return;
    }
    if (!mounted) return;
    setState(() => _homeHistoryLoading = true);

    await di.locator<AppRepository>().getUploadsHistoryList(
      AppRequestBody(value: MainRequest(UserId: user.userId)),
      callBack: ApiCallBack<HistoryListResponse>(
        onSuccess: (response) {
          if (!mounted) return;
          final list = response.historyList ?? [];
          setState(() {
            _homeHistory = list.take(5).toList();
            _homeHistoryLoading = false;
          });
        },
        onError: (result) {
          if (!mounted) return;
          setState(() => _homeHistoryLoading = false);
          AppMethods.showMySnackBar(context, Text(result.ErrMsg.toString()));
        },
      ),
    );
  }

  Future<void> _loadRandomTips() async {
    final lang = context.locale.languageCode;
    final all = await HealthTipsLoader.loadAllForLanguage(lang);
    final pick = HealthTipsLoader.pickRandom(all, 5, Random());
    if (!mounted) return;
    setState(() {
      _randomTips = pick;
      _tipsReady = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return
      Scaffold(
          body:
          Container (width: double.infinity, decoration:  BoxDecoration(gradient: getScreenGradient()), child : SafeArea(child: _pageBody())
        )
      );
  }


   List<ArticleModel> infoList = [];
  
   _pageBody() {
     return BlocConsumer<MainBloc, MainState>(
       listener: (context, scrnState) async {
         if (scrnState is ArticlesLoaded) {
           infoList..clear()..addAll(scrnState.articles);
           setState(() {});
         }
         if (scrnState is ArticlesError) {setState(() {});}
       },
       builder: (context, state) {
         final isLoading = state is ArticlesLoading && infoList.isEmpty;
         final isEmpty = state is ArticlesLoaded && infoList.isEmpty;
         final isError = state is ArticlesError && infoList.isEmpty;


         return CustomScrollView(
             slivers: [
               SliverAppBar(
                 expandedHeight: 120,
                 pinned: true,
                 centerTitle: true,

                 flexibleSpace: FlexibleSpaceBar(
                   centerTitle: false,
                   background:

                   Container(
                     padding: EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                     child:
                     Row(
                       mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         SizedBox(
                             width: Dimensions.getWidth(context, 15),
                             height: Dimensions.getWidth(context, 15),
                             child : Image.asset(ProjectAssets.img.logo.path)),

                         const SizedBox(width: 10,),
                         _welcomeWidget(_firstName(userDataModel?.name)),
                         Expanded(child: Container()),

                         Container(
                           decoration: BoxDecoration(
                             color: Colors.white.withOpacity(0.8),
                             shape: BoxShape.circle,
                             boxShadow: [
                               BoxShadow(
                                 color: Colors.black.withOpacity(0.1),
                                 blurRadius: 8,
                                 offset: Offset(0, 2),
                               ),
                             ],
                           ),
                           child: IconButton(
                             onPressed: () {},
                             icon: const Icon(CupertinoIcons.bell, color: Colors.black54,),
                             padding: EdgeInsets.all(8),
                             constraints: BoxConstraints(),
                             iconSize: 24,
                           ),
                         ),
                         // _actionsWidget()
                       ],
                     ),
                   ),
                 ),
               ),


               // History List
               if (_homeHistoryLoading || _homeHistory.isNotEmpty)
                 SliverToBoxAdapter(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Padding(
                         padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                         child: Text(Strings.prev_diagnosis.tr(), style: cairoRegular.copyWith( color: Colors.black87, fontSize: 20,)),
                       ),
                       SizedBox(
                         height: 148,
                         child: _homeHistoryLoading ?
                         ListView.separated(
                           scrollDirection: Axis.horizontal,
                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                           itemCount: 5,
                           separatorBuilder: (_, __) => const SizedBox(width: 12),
                           itemBuilder: (_, __) => _homeHistoryShimmerCard(),
                         ) :
                         ListView.separated(
                           scrollDirection: Axis.horizontal,
                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                           itemCount: _homeHistory.length,
                           separatorBuilder: (_, __) => const SizedBox(width: 12),
                           itemBuilder: (context, index) => _homeHistoryCompactCard(_homeHistory[index]),
                         ),
                       ),
                       const SizedBox(height: 8),
                     ],
                   ),
                 ),




               // Tips List
               if (_tipsReady && _randomTips.isNotEmpty)
                 SliverToBoxAdapter(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Padding(
                         padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                         child: Text(Strings.healthTips.tr(), style: cairoRegular.copyWith( color: Colors.black87, fontSize: 20,)),
                       ),
                       SizedBox(
                         height: 168,
                         child: ListView.separated(
                           scrollDirection: Axis.horizontal,
                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                           itemCount: _randomTips.length,
                           separatorBuilder: (_, __) => const SizedBox(width: 12),
                           itemBuilder: (context, index) => _tipCardWidget(_randomTips[index]),
                         ),
                       ),
                       const SizedBox(height: 8),
                     ],
                   ),
                 ),



               // News List

               if (!isEmpty && !isError)
                 SliverList(
                   delegate: SliverChildBuilderDelegate(
                     childCount: (isLoading ? 6 : infoList.length) + 1,
                     (context, index) {
                       if (index == 0) {
                         return Padding(
                           padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2),

                           child: Text(Strings.lblNews.tr(), style: cairoRegular.copyWith( color: Colors.black87, fontSize: 20,)),

                         );
                       }
                       
                       if (isLoading) {
                         return _articleShimmerItemWidget();
                       }
                       
                       return _newsItemWidget(infoList[index - 1]);
                     },
                   ),
                 ),
               if (!isLoading && (isEmpty || isError))
                 SliverFillRemaining(
                   hasScrollBody: false,
                   child: _noDataWidget(),
                 ),
             ],
           );

       },
     );
   }



   String _firstName(String? fullName) {
     if (fullName == null) return '';
     final t = fullName.trim();
     if (t.isEmpty) return '';
     return t.split(RegExp(r'\s+')).first;
   }

   Widget _homeHistoryShimmerCard() {
     return SizedBox(
       width: 136,
       child: Material(
         elevation: 2,
         borderRadius: BorderRadius.circular(12),
         clipBehavior: Clip.antiAlias,
         color: Colors.white,
         child: Shimmer(
           child: Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
               Container(
                 height: 88,
                 color: Colors.grey.shade300,
               ),
               Padding(
                 padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Container(
                       height: 12,
                       width: double.infinity,
                       decoration: BoxDecoration(
                         color: Colors.grey.shade300,
                         borderRadius: BorderRadius.circular(6),
                       ),
                     ),
                     const SizedBox(height: 6),
                     Container(
                       height: 12,
                       width: 72,
                       decoration: BoxDecoration(
                         color: Colors.grey.shade300,
                         borderRadius: BorderRadius.circular(6),
                       ),
                     ),
                   ],
                 ),
               ),
             ],
           ),
         ),
       ),
     );
   }

   Widget _homeHistoryCompactCard(HistoryModel model) {
     final isArabic = context.locale.languageCode == 'ar';
     final classTitle = localizedSkinClassName(model.primaryDetectionLabel, isArabic: isArabic);
     final titleText = model.isHealthy == '1' ? Strings.healthy.tr() : (classTitle ?? Strings.inflamed.tr());
     final id = model.id;
     final heroTag = (id != null && id.isNotEmpty) ? 'history_diagnose_img_$id' : null;

     Widget buildImage() {
       return Image.network(
         AppMethods.resolveMediaImageUrl(model.imagePath),
         fit: BoxFit.cover,
         width: double.infinity,
         height: 136,
         loadingBuilder: (context, child, loadingProgress) {
           if (loadingProgress == null) return child;
           return Center(
             child: CircularProgressIndicator(
               strokeWidth: 2,
               value: loadingProgress.expectedTotalBytes != null ?
               loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes! : null,
             ),
           );
         },
         errorBuilder: (context, exception, stackTrace) {
           return Image.asset(
             ProjectAssets.img.logo.path,
             fit: BoxFit.contain,
           );
         },
       );
     }

     return SizedBox(
       width: 136,
       child: Material(
         elevation: 2,
         shadowColor: Colors.black26,
         borderRadius: BorderRadius.circular(12),
         clipBehavior: Clip.antiAlias,
         child: InkWell(
           onTap: () async {
             if (id == null || id.isEmpty) return;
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
           child: Stack(
             alignment: Alignment.center,
             children: [
               SizedBox(height: 136, child: heroTag != null ? Hero(tag: heroTag, child: buildImage()) : buildImage()),
               Container(
                 width: double.infinity,
                 height: double.infinity,
                 alignment: Alignment.center,
                 decoration: BoxDecoration(color: colorPrimary.withOpacity(0.5)),
                 padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                 child: Center(
                   child: Text(titleText, maxLines: 2, overflow: TextOverflow.ellipsis,
                     style: cairoMedium.copyWith(fontSize: 13, height: 1.25, color: Colors.black87,),
                   ),
                 ),
               ),
             ],
           ),
         ),
       ),
     );
   }

   Widget _tipCardWidget(HealthTip tip) {
     return SizedBox(
       width: 168,
       child: Material(
         elevation: 2,
         shadowColor: Colors.black26,
         borderRadius: BorderRadius.circular(12),
         clipBehavior: Clip.antiAlias,
         color: Colors.white,
         child: InkWell(
           onTap: () {
             context.pushRoute(TipDetailsRoute(tip: tip));
           },
           child: Stack(
             alignment: Alignment.center,
             children: [
               SizedBox(height: 168, child: TipImage(image: tip.image, imageSource: tip.imageSource, heroTag: tip.heroImageTag, fit: BoxFit.cover)),
               Container(
                 width: double.infinity,
                 height: double.infinity,
                 alignment: Alignment.center,
                 decoration: BoxDecoration(color: colorPrimary.withOpacity(0.5)),
                 padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                 child: Center(
                   child: Text(tip.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                     style: cairoBold.copyWith(fontSize: 13, height: 1.25, color: Colors.black,),
                   ),
                 ),
               ),
             ],
           ),
         ),
       ),
     );
   }

   _welcomeWidget(String userName){
    return
      Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 5,),

          Text(_getGreeting(), style: cairoMedium.copyWith( color: Colors.black54, fontSize: 20,)),
          Text(userName, style: cairoBold.copyWith( color: Colors.black87, fontSize: 16,)),
        ],
      );
  }


   String _getGreeting(){
     final now = DateTime.now();
     final hour = now.hour;
     final weekDay = now.weekday;
     if(weekDay==DateTime.friday){
       return Strings.blessedFriday.tr();
     }

     if(hour >= 6 && hour < 12){
       return Strings.goodMorning.tr();
     }
     else if(hour >= 12 && hour < 17){
       return Strings.haveANiceDay.tr();
     }
     else if(hour >= 18 && hour < 23){
       return Strings.goodEvening.tr();
     }
     else return Strings.welcomeBack.tr();
   }




  _newsItemWidget(ArticleModel model){
    final imgSide = Dimensions.getWidth(context, 25);
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final cacheW = (imgSide * dpr).round();
    final cacheH = (imgSide * dpr).round();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            context.router.push(NewsDetailsRoute(model: model));
          },
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Container(
                  width: imgSide,
                  height: imgSide,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: getShadow(colorPrimaryLight.withOpacity(0.3)),
                  ),
                  child: Hero(
                    tag: model.heroTag,
                    child: AppNetworkImage(
                      url: model.imgUrl,
                      placeholderAssetPath: ProjectAssets.img.logo.path,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(12),
                      cacheWidth: cacheW,
                      cacheHeight: cacheH,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          model.title ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          model.displayBody,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.black.withOpacity(0.65),
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        // Metadata row
                        Row(
                          children: [
                            if (model.publishedAt != null) ...[
                              Icon(Icons.access_time, size: 11, color: Colors.grey.shade500),
                              SizedBox(width: 4),
                              Text(
                                AppMethods.formatShortDate(model.publishedAt, context),
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                              ),
                            ],
                            if (model.publishedAt != null && model.sourceName != null)
                              SizedBox(width: 12),
                            if (model.sourceName != null) ...[
                              Expanded(
                                child: Text(
                                  model.sourceName!,
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Widget _articleShimmerItemWidget() {
    final imgSide = Dimensions.getWidth(context, 25);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
      child: Shimmer(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: imgSide,
                height: imgSide,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 14,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 14,
                      width: MediaQuery.of(context).size.width * 0.55,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 12,
                      width: MediaQuery.of(context).size.width * 0.35,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _noDataWidget() {
    return Center(
      child: Container(
        color: Colors.transparent,
        padding: const EdgeInsets.symmetric(horizontal: 30),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
              width: Dimensions.getWidth(context, 30),
              height: Dimensions.getWidth(context, 30),
              child: Image.asset(ProjectAssets.img.icNodata.path),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(Strings.noData.tr(), style: cairoRegular.copyWith( color: colorPrimaryDark, fontSize: 18,)),
            ),
            const SizedBox(height: 10),
            MainButton(
              text: Strings.retry.tr(),
              suffixWidget: const Icon(Icons.refresh, color: Colors.white),
              onTap: () {
                infoList.clear();
                setState(() {});
                BlocProvider.of<MainBloc>(context).add(const LoadArticlesEvent());
              },
            ),
          ],
        ),
      ),
    );
  }






}

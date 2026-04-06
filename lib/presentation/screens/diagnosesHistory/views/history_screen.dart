import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/config/strings.dart';
import 'package:skin_scope/domain/models/history.dart';
import 'package:skin_scope/domain/models/user.dart';
import 'package:skin_scope/presentation/screens/diagnosesHistory/bloc/history_bloc.dart';
import 'package:skin_scope/presentation/sharedWidgets/app_texts.dart';
import 'package:skin_scope/presentation/sharedWidgets/main_button.dart';
import 'package:skin_scope/utils/common_themes.dart';
import 'package:skin_scope/utils/shared_prefrences_helper.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../config/app_dimensions.dart';
import '../../../../config/colors.dart';
import '../../../../config/theme/gen/assets.gen.dart';
import '../../../../utils/app_methods.dart';
import '../widgets/history_item_widget.dart';
import '../widgets/history_shimmer_item.dart';

@RoutePage()
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  HistoryScreenState createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  SharedPreferences preferences = GetIt.instance();

  @override
  void initState() {
    super.initState();
    userData = getUser();
    isLoading = true;
    BlocProvider.of<HistoryBloc>(context).add(GetDataFromServer(userId: userData!.userId));
  }

  Future<void> _refreshData() async {
    BlocProvider.of<HistoryBloc>(context).add(GetDataFromServer(userId: userData!.userId));
  }

  bool isLoading = false;
  bool isDataError = false;
  User? userData;

  List<HistoryModel> historyList = [];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: statusBarColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: statusBarColor,
        surfaceTintColor: Colors.transparent,
        title: Text(Strings.prev_diagnosis.tr(),),
        centerTitle: true,
      ),
      body: SafeArea(
        child: isDataError ?
        _noDataWidget() :
        Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          width: double.infinity,
          decoration: BoxDecoration(gradient: getScreenGradient()),
          child: _pageBody(),
        ),
      ),
    );
  }

  Widget _pageBody() {
    return BlocConsumer<HistoryBloc, HistoryState>(
      listener: (context, lvlState) async {
        if (lvlState is HistoryScreenStarted) {
          historyList.clear();
          isDataError = false;
          BlocProvider.of<HistoryBloc>(context).add(GetDataFromServer(userId: userData!.userId));
        }
        if (lvlState is DeleteHistoryITemSuccess) {
          AppMethods.showMySnackBar(context, Text(lvlState.message));
          BlocProvider.of<HistoryBloc>(context).add(GetDataFromServer(userId: userData!.userId));
        }
        if (lvlState is IsDataLoading) {
          isLoading = lvlState.isLoading;
          setState(() {});
        }
        if (lvlState is IsDataError) {
          AppMethods.showMySnackBar(context, Text(lvlState.error));
          isLoading = false;
          isDataError = true;
          setState(() {});
        }
        if (lvlState is GetHistoryListSuccess) {
          historyList.clear();
          historyList.addAll(lvlState.historyList);
          isLoading = false;
          isDataError = false;
          setState(() {});
        }
      },
      builder: (context, state) {
        if (isLoading && historyList.isEmpty) {
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: 6,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) => const HistoryShimmerItem(),
          );
        }

        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isLoading && historyList.isNotEmpty)
              const LinearProgressIndicator(
                minHeight: 2,
                backgroundColor: Colors.transparent,
              ),
            Expanded(
              child: historyList.isEmpty && !isDataError
                  ? _emptyHistoryState()
                  : RefreshIndicator(
                      color: colorPrimaryDark,
                      onRefresh: _refreshData,
                      child: ListView.builder(
                        itemCount: historyList.length,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1),
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemBuilder: (context, index) {
                          return HistoryItemWidget(
                            model: historyList[index],
                            userData: userData!,
                          );
                        },
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _emptyHistoryState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: MediaQuery.sizeOf(context).height * 0.12),
        Icon(Icons.history_edu_outlined, size: 72, color: textColor2.withOpacity(0.6)),
        const SizedBox(height: 16),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: AppText(
              text: Strings.noData.tr(),
              color: colorPrimaryDark,
              size: 18,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: MainButton(
            text: Strings.retry.tr(),
            suffixWidget: const Icon(Icons.refresh, color: Colors.white),
            onTap: _refreshData,
          ),
        ),
      ],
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
              child: AppText(
                text: Strings.noData.tr(),
                color: colorPrimaryDark,
                size: 18,
              ),
            ),
            const SizedBox(height: 10),
            MainButton(
              text: Strings.retry.tr(),
              suffixWidget: const Icon(Icons.refresh, color: Colors.white),
              onTap: () {
                _refreshData();
              },
            ),
          ],
        ),
      ),
    );
  }
}

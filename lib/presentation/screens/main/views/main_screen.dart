import 'package:auto_route/auto_route.dart';
import 'package:skin_scope/config/app_dimensions.dart';
import 'package:skin_scope/config/strings.dart';
import 'package:skin_scope/config/theme/gen/assets.gen.dart';
import 'package:skin_scope/presentation/screens/home/views/home_screen.dart';
import 'package:skin_scope/presentation/screens/newDiagnose/views/diagnose_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../config/colors.dart';
import '../../../sharedWidgets/confirmation_dialog.dart';
import '../../profile/view/profile_screen.dart';
import '../widgets/animated_ai_scan_icon_widget.dart';



@RoutePage()
class MainScreen  extends StatefulWidget {
  const MainScreen({super.key});


  @override
  MainScreenState createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> with SingleTickerProviderStateMixin {


  PageController? _pageController;
  int _pageIndex = 0;
  late List<Widget> _screens;



  int selected = 0;
  bool heart = false;
  final controller = PageController();

  @override
  void dispose() {
    _pageController?.dispose();
    controller.dispose();
    super.dispose();
  }

  Future<void> _handleBackButton() async {
    if (_pageIndex != 0) {
      _setPage(0);
      return;
    }
    showDialog(
        context: context,
        builder: (ctx) {
          return ConfirmationDialog(
              title: Strings.exitAppTitle.tr(),
              hint: Strings.exitAppMessage.tr(),
              icon: Icons.exit_to_app,
              confirmText: Strings.exitApp.tr(),
              iconColor: Colors.red.shade600,
              onConfirmClick: () { if (context.mounted) SystemNavigator.pop();}
          );
        },
      );
  }

  @override
  void initState() {
    super.initState();
    _pageIndex = 0;
    _pageController = PageController(initialPage: 0);
    _screens = [
      const HomeScreen(),
      const DiagnoseScreen(),
      const ProfileScreen(),
    ];

  }

  void _setPage(int pageIndex) {
    if (_pageIndex != pageIndex) {
      setState(() {
        _pageIndex = pageIndex;
        _pageController!.jumpToPage(pageIndex);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;


    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (didPop) return;
        _handleBackButton();
      },
      child: Scaffold(
      extendBody: true,
        body:
        Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom:  Dimensions.getHeight(context, 12) ),
              child: PageView.builder(
                controller: _pageController,
                itemCount: _screens.length,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) => _screens[index],
              ),
            ),


            Align(
              alignment: Alignment.bottomCenter,
              child:

              Container(
                width: size.width,
                height: Dimensions.getHeight(context, 8),
                margin: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  borderRadius:  BorderRadius.circular(Dimensions.radiusExtraLarge),
                  color: Theme.of(context).cardColor,
                ),


                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [

                          Expanded(
                            child:
                            SizedBox(
                              height: double.infinity,
                              child: BottomNavItemWidget(
                                title: context.tr(Strings.main_screen),
                                selectedIcon: const Icon(Icons.home, color: colorPrimaryButton,size: 30,),
                                unSelectedIcon: const Icon(Icons.home_outlined, color: colorPrimaryButton,size: 29,),
                                isSelected: _pageIndex == 0,
                                onTap: () => _setPage(0),
                              ),
                            ),
                          ),



                          Container(
                            width: Dimensions.getWidth(context, 20),
                            height: Dimensions.getWidth(context, 15),
                            alignment: Alignment.bottomCenter,
                            child: InkWell(
                              onTap: () => _setPage(1),
                            ),
                          ),


                          Expanded(
                            child: SizedBox(
                              height: double.infinity,
                              child: BottomNavItemWidget(
                                title: context.tr(Strings.myAccount),
                                selectedIcon: const Icon(Icons.person, color: colorPrimaryButton, size: 30,),
                                unSelectedIcon: const Icon(CupertinoIcons.person, color: colorPrimaryButton,size: 29,),
                                isSelected: _pageIndex == 2,
                                onTap: () => _setPage(2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    Align(
                      alignment: Alignment.topCenter, // Use Align for precise positioning
                      child: GestureDetector(
                        onTap: () => _setPage(1),
                        child:
                        Center(
                          heightFactor: 0.0799,
                          child: Container(
                            width: Dimensions.getWidth(context, 24),
                            height: Dimensions.getWidth(context, 24),
                          // padding: const EdgeInsets.all(1.0),
                          decoration: BoxDecoration(
                            color: _pageIndex == 1 ? colorPrimaryButton : Theme.of(context).primaryColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: colorPrimaryLight, width: 7,),
                          ),
                          child:
                          ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child:
                            Center(
                                child:
                                // SvgPicture.asset(
                                //   ProjectAssets.img.icScanner.path,
                                //   width: 30,
                                //   height: 30,
                                //   colorFilter: ColorFilter.mode(_pageIndex == 1 ? Theme.of(context).primaryColor : Colors.black, BlendMode.srcIn), // Change color
                                // )

                                AnimatedAiScanIconWidget(
                                  assetPath: ProjectAssets.img.icScanner.path,
                                  size: 30,
                                  colorFilter: ColorFilter.mode(_pageIndex == 1 ? Theme.of(context).primaryColor : Colors.black, BlendMode.srcIn), // Change color

                                ),


                              ),



                          ),




                        ),
                      ),
                      ),
                    )

                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }






}



class BottomNavItemWidget extends StatelessWidget {
  final Widget selectedIcon;
  final Widget unSelectedIcon;
  final String title;
  final Function? onTap;
  final bool isSelected;
  const BottomNavItemWidget({super.key, this.onTap, this.isSelected = false, required this.title, required this.selectedIcon, required this.unSelectedIcon});

  @override
  Widget build(BuildContext context) {
    return 
      InkWell(
        borderRadius:  BorderRadius.vertical(top: Radius.circular(Dimensions.radiusLarge)),
        onTap: onTap as void Function()?,
        child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              isSelected ?
              Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  selectedIcon,
                  SizedBox(height: 3,),

                  Container(
                    width: 5, height: 5,
                    decoration: const BoxDecoration(color: colorPrimaryButton, shape: BoxShape.circle),
                  )

                  ]
              ) : unSelectedIcon,

              SizedBox(width: isSelected ? Dimensions.paddingSizeExtraSmall : Dimensions.paddingSizeSmall),

              Text(
                title,
                style: TextStyle(
                    color: isSelected ? Colors.black : Colors.black54,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w300,
                    fontSize: isSelected ? 11 : 10),
              ),

        ]),
      );
  }
}




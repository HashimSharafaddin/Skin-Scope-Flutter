import 'package:skin_scope/config/app_dimensions.dart';
import 'package:flutter/widgets.dart';

import '../../config/theme/gen/assets.gen.dart';

class AppLogoHorizontal extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return
      Directionality(
          textDirection: TextDirection.ltr,
          child:
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [


              Container(
                width: Dimensions.getWidth(context, 25),
                height: Dimensions.getWidth(context, 25),
                child : Image.asset(ProjectAssets.img.logo.path),
              ),



            ],
        )

      );
  }

}
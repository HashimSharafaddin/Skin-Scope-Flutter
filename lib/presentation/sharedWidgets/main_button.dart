import 'package:flutter/material.dart';

import '../../config/colors.dart';




class MainButton extends StatelessWidget {
  final String? text;
  final VoidCallback onTap;
  final Widget? prefixWidget;
  final double? fontSize;
  final Widget? suffixWidget;
  final Color? color;
  final Color? textColor;

  MainButton({
    Key? key,
    required this.text,
    required this.onTap,
    this.fontSize = 16,
    this.prefixWidget,
    this.suffixWidget,
    this.color = colorPrimaryButton,
    this.textColor = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return

      SizedBox(
        width: double.infinity,
        child: ElevatedButton(

          style:
          ButtonStyle(
            shape: MaterialStateProperty.all(RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
            backgroundColor: MaterialStateProperty.all(color),
            padding: MaterialStateProperty.all(EdgeInsets.all(11)),
            elevation: MaterialStateProperty.all(5),
            shadowColor: MaterialStateProperty.all(Colors.black54.withOpacity(0.3)),

          ),
          onPressed: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              prefixWidget ?? Container(),
              const SizedBox(width: 8),
              Text(
                text!,
                style: TextStyle(fontSize: fontSize,color: textColor),
                textAlign: TextAlign.center,
              ),
              suffixWidget ?? Container(),
            ],
          ),
        ),
      );
  }
}

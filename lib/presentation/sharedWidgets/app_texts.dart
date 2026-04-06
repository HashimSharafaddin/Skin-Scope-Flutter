

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppText extends StatelessWidget {

  double size;
  final String? text;
  final Color color;
  final bool isBold;

  AppText({Key? key,
    this.size= 30,
    this.isBold= false,
    required this.text,
    this.color = Colors.black54}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text==null?'':text!,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: isBold?FontWeight.bold:FontWeight.normal
      ),
    );
  }
  }
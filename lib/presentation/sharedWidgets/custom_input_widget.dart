import 'package:flutter/material.dart';
import '../../config/app_dimensions.dart';
import '../../config/colors.dart';

class CustomInputWidget extends StatelessWidget {
  final String? hintText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? endIcon;
  final double? height;
  final String? topLabel;
  final double? textSize;
  final FormFieldSetter<String>? onSaved;
  final VoidCallback? onComplete;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? action;
  final Key? kKey;
  final TextEditingController? kController;
  final String? kInitialValue;
  final int maxLines;
  final bool isEditable;
  final bool obscureText;


  CustomInputWidget({super.key,
    this.hintText,
    this.prefixIcon,
    this.endIcon,
    this.height ,
    this.topLabel = "",
    this.textSize = 14,
    this.onSaved,
    this.keyboardType,
    this.action = TextInputAction.done,
    this.onComplete,
    this.errorText,
    this.onChanged,
    this.validator,
    this.kKey,
    this.kController,
    this.kInitialValue,
    this.maxLines = 1,
    this.isEditable = true,
    this.obscureText = false,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        topLabel!.isNotEmpty?
        Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(topLabel!, style: TextStyle(fontSize: (textSize!-2)),)):
        Container(),
        SizedBox(height: Dimensions.getHeight(context, 0.9)),
        TextFormField(
          readOnly: !isEditable,
          initialValue: kInitialValue,
          controller: kController,
          key: kKey,
          textAlign:  TextAlign.start,
          keyboardType: keyboardType,
          textInputAction: action,
          onSaved: onSaved,
          onEditingComplete: onComplete,
          onChanged: onChanged,
          // textAlignVertical: TextAlignVertical.center,
          validator: validator,
          obscureText: obscureText,
          style:  TextStyle(fontSize: textSize, color: isEditable ? Colors.black : Colors.black),
          minLines: maxLines>1? maxLines : 1,
          maxLines: maxLines,
          decoration: InputDecoration(
              prefixIcon: prefixIcon,
              suffixIcon: endIcon,
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(25.0),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(25.0),
                borderSide: BorderSide(color: colorPrimary.withOpacity(0.2), width: 1),
              ),
              errorBorder: OutlineInputBorder(
                gapPadding: 30,
                  borderRadius: BorderRadius.circular(25.0),
                borderSide: BorderSide(color: Colors.red.withOpacity(0.5), width: 1)
              ),
              focusedErrorBorder: OutlineInputBorder(
                gapPadding: 30,
                  borderRadius: BorderRadius.circular(25.0),
                  borderSide: BorderSide(color: Colors.red.withOpacity(0.5), width: 1)
              ),
              hintText: hintText,
              errorText: errorText),
        )
      ],
    );
  }



}

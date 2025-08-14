import 'package:flutter/material.dart';

import '../utils/custom_colors.dart';
class LabelValueTxt extends StatelessWidget {
  final String? label;
  final String? value;
  final Color? textColor;
  const LabelValueTxt({super.key, required this.label,required this.value, this.textColor});

  @override
  Widget build(BuildContext context) {
    return Visibility(
      visible: (value ?? "").isNotEmpty == true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10,vertical: 5),
        child: Row(
          children: [
            SizedBox(width:MediaQuery.sizeOf(context).width * 0.3 ,child: Text(label ?? "",textAlign: TextAlign.start,style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.04,color: textColor ?? CustomColors.black,fontWeight: FontWeight.w600))),
            Text("  :  ",style: TextStyle(fontSize: 18,color: textColor ?? CustomColors.black,fontWeight: FontWeight.w700)),
            SizedBox(width:MediaQuery.sizeOf(context).width * 0.4 ,child: Text(value ?? "",textAlign: TextAlign.start,style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.04,color: textColor ?? CustomColors.black,fontWeight: FontWeight.w600)))
          ],
        ),
      ),
    );
  }
}

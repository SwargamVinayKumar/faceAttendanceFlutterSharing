import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../utils/custom_colors.dart';

class PrimaryButton extends StatelessWidget {
  final String buttonTxt;
  final VoidCallback buttonClick;
  const PrimaryButton({super.key, required this.buttonTxt, required this.buttonClick});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap:buttonClick,
      child: Container(
        height: 40,
        width: double.infinity,
        decoration: BoxDecoration(
            color: CustomColors.primary
            ,borderRadius: BorderRadius.circular(10)
        ),
        child: Center(child: Text(buttonTxt,style: TextStyle(color: Colors.white,fontWeight: FontWeight.w700,fontSize: 16),),),
      ),
    );
  }
}


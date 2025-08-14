import 'package:face_attendance_flutter/utils/app_styles.dart';
import 'package:flutter/material.dart';
import '../utils/custom_colors.dart';

class LabelImageButton extends StatelessWidget {
  final String image;
  final String labelTxt;
  final VoidCallback? onClick;
  const LabelImageButton({super.key,required this.onClick, required this.image, required this.labelTxt});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: InkWell(onTap:onClick,
        child: Container(
          decoration:AppStyles.secondaryContainerStyle,
          child:Center(
            child:Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment:CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  SizedBox(width: 60,height: 60,child:Image.asset(image)),
                  const SizedBox(height: 10),
                  SizedBox(width:130,height: 70,child: Center(child: Text(labelTxt,textAlign: TextAlign.center,style: TextStyle(fontSize: MediaQuery.of(context).size.width * 0.038,fontWeight: FontWeight.w600,color: CustomColors.textColor),))),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

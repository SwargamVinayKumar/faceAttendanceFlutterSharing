import 'package:face_attendance_flutter/utils/app_styles.dart';
import 'package:flutter/material.dart';

import '../utils/custom_colors.dart';

class LocationBottomSheet extends StatelessWidget {
  const LocationBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Container(
        decoration: AppStyles.bottomBg,child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 20),
          child: Center(
            child: IntrinsicWidth(
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: 20),
               Center(child: SizedBox(height: 150,width: 150,child: Image.asset("assets/images/fetching_location.png"))),
                SizedBox(height: 20),
                SizedBox(width:MediaQuery.sizeOf(context).width * 0.6 ,child: Text("Fetching Location",textAlign: TextAlign.start,style: TextStyle(fontSize: 18,color: CustomColors.black,fontWeight: FontWeight.w600))),
                SizedBox(width:MediaQuery.sizeOf(context).width * 0.45 ,child: Text("Please Wait..",textAlign: TextAlign.start,style: TextStyle(fontSize: 18,color: CustomColors.gray,fontWeight: FontWeight.w600))),
                SizedBox(height: 20),
              ],),
            ),
          ),
        ),),
    );
  }
}

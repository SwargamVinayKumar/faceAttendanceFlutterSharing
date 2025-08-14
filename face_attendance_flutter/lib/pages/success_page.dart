import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class SuccessPage extends StatelessWidget {
  const SuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onInit: (){
        Future.delayed(Duration(seconds: 2), () {
         Get.close(2);
        });
      },
      child: Scaffold(body:Container(
          decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [CustomColors.primary, CustomColors.secondary], // Define your gradient colors
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),height: double.infinity,width: double.infinity,child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(child: SizedBox()),
          SizedBox(width: MediaQuery.sizeOf(context).width * 0.7,child: Text("Employee Enrolled Successfully",style: TextStyle(fontSize: 35,color: CustomColors.white,fontWeight: FontWeight.w600))),
          SizedBox(height: 20),
          SizedBox(width: MediaQuery.sizeOf(context).width * 0.7,child: Text("Note : Employee Should Upload Id proof and face Enrollment And Complete Registering",style: TextStyle(fontSize: 18,color: CustomColors.white,fontWeight: FontWeight.w600))),
          Expanded(child: SizedBox()),
          SizedBox(width:200,height: 200,child: Image.asset("assets/images/success.png")),
          Expanded(child: SizedBox()),
          SizedBox(height: 20),
        ],
      ))),
    );
  }
}

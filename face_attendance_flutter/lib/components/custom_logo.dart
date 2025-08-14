import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:flutter/material.dart';

import '../utils/custom_colors.dart';
import 'package:get/get.dart';

import '../utils/preference_manager.dart';
import '../view_model/auth_view_model.dart';

class CustomLogo extends StatefulWidget {
  final double height;
  final double width;
  const CustomLogo({super.key, required this.height, required this.width});

  @override
  State<CustomLogo> createState() => _CustomLogoState();
}

class _CustomLogoState extends State<CustomLogo> {
  String selectedValue = '';
  final preferenceManager = Get.put(PreferenceManager());
  final authViewModel = Get.put(AuthViewModel());
  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onInit: () {
        final entity = authViewModel.entity.value;
        setState(() {
          selectedValue = entity;
        });
      },
      child: SizedBox(
        height:widget.height ,
        width:widget.width,
        child: Center(
          child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Image.asset(selectedValue == "PVVNL" ? 'assets/images/app_logo.png' : selectedValue == "DVVNL" ? 'assets/images/dvvnl_logo.png' : 'assets/images/entity.jpg',height: widget.height * 0.8),
                SizedBox(width:widget.height * 0.05),
                Column(crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(selectedValue,style: TextStyle(fontSize: widget.height * 0.25,color: CustomColors.black,fontWeight: FontWeight.w700)),
                    Text("Facial Attendance",style: TextStyle(fontSize: widget.height * 0.2,color: CustomColors.black,fontWeight: FontWeight.w600))
                  ],)
              ]),
        ),
      ),
    );
  }
}

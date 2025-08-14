import 'package:face_attendance_flutter/components/custom_edit_txt.dart';
import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/components/primary_button.dart';
import 'package:face_attendance_flutter/pages/success_page.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class EnrollNewEmployeePage extends StatefulWidget {
  const EnrollNewEmployeePage({super.key});

  @override
  State<EnrollNewEmployeePage> createState() => _EnrollNewEmployeePageState();
}

class _EnrollNewEmployeePageState extends State<EnrollNewEmployeePage> {
  final TextEditingController employeeName = TextEditingController();
  final TextEditingController employeeDesignation = TextEditingController();
  final TextEditingController employeeDepartment = TextEditingController();
  final TextEditingController employeePersonnelArea = TextEditingController();
  final TextEditingController employeeSubPersonnelArea = TextEditingController();
  final TextEditingController employeeGroup = TextEditingController();
  final TextEditingController employeeSubGroup = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: CustomColors.white,body: SafeArea(top:true,child:
    Column(children: [
      Heading(buttonTxt: "Enroll New Employee",buttonClick: (){
        Get.back();
      },),
      Expanded(child: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: SizedBox(width:200,child: Text("Employee  Details",textAlign: TextAlign.start,style: TextStyle(color: CustomColors.textColor,fontWeight: FontWeight.w700,fontSize: 20),)),
            ),
          CustomEditTxt(controller: employeeName, label: "Employee Name", hint: "Enter Employee Name"),
          CustomEditTxt(controller: employeeDesignation, label: "Employee Designation", hint: "Enter Employee Designation"),
          CustomEditTxt(controller: employeeDepartment, label: "Employee Department", hint: "Enter Employee Department"),
          CustomEditTxt(controller: employeePersonnelArea, label: "Employee Personnel Area", hint: "Enter Employee Personnel Area"),
          CustomEditTxt(controller: employeeSubPersonnelArea, label: "Employee Sub Personnel Area", hint: "Enter Employee Sub Personnel Area"),
          const SizedBox(height:50),
          PrimaryButton(buttonTxt: "Confirm And Enroll", buttonClick: (){
            Get.to(() => const SuccessPage());
          }),
            const SizedBox(height:20),
        ],),
      ),))
    ],)),);
  }
}

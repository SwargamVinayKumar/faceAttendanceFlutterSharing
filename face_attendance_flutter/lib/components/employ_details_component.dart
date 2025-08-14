import 'dart:typed_data';

import 'package:face_attendance_flutter/components/custom_progress_bar.dart';
import 'package:face_attendance_flutter/components/primary_button.dart';
import 'package:face_attendance_flutter/pages/enroll_employee_screen_page.dart';
import 'package:face_attendance_flutter/response_model/auth_response_model.dart';
import 'package:face_attendance_flutter/utils/app_styles.dart';
import 'package:face_attendance_flutter/view_model/attendance_view_model.dart';
import 'package:flutter/material.dart';

import '../request_model/attedance_request_model.dart';
import '../utils/auth_utils.dart';
import '../utils/custom_colors.dart';
import 'label_value_txt.dart';
import 'package:get/get.dart';

class EmployDetailsComponent extends StatelessWidget {
  final EmployeeDataModel? employeeDataModel;
  final bool enrollEmployee;
  final bool? optionForAttendance;
  const EmployDetailsComponent({super.key, required this.employeeDataModel, required this.enrollEmployee, this.optionForAttendance});

  get label => null;

  @override
  Widget build(BuildContext context) {
    final attendanceViewModel = Get.put(AttendanceViewModel());
    final Uint8List? newImageBytes = AuthUtils.decodeBase64Image(employeeDataModel?.template ?? "");
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal:5,vertical: 5),
      child: Container(decoration: AppStyles.googleContainerStyle,child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(children: [
          Row(children: [
            newImageBytes == null ? const SizedBox() : ClipRRect(borderRadius: BorderRadius.circular(200),child: SizedBox(width:30,height:30,child:Image.memory(newImageBytes!))),
            const SizedBox(width: 10),
            SizedBox(width:MediaQuery.sizeOf(context).width * 0.5 ,child: Text(employeeDataModel?.name ?? "",textAlign: TextAlign.start,style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w700)))
          ],),
          const SizedBox(height: 20),
          LabelValueTxt(label: "Personnel Id", value: employeeDataModel?.id ?? ""),
          LabelValueTxt(label: "Department Name", value: employeeDataModel?.departmentName),
          LabelValueTxt(label: "Designation", value: employeeDataModel?.designation ?? ""),
          LabelValueTxt(label: "Sub Station", value: employeeDataModel?.subStation ?? ""),
          LabelValueTxt(label: "Sub Division", value: employeeDataModel?.subDivision ?? ""),
          Visibility(
            visible: newImageBytes ==  null && enrollEmployee == true,
            child: PrimaryButton(buttonTxt: "Enroll", buttonClick: () {
              Get.to(() => EnrollEmployeeScreenPage(employeeDataModel: employeeDataModel));
            },),
          ),
          Visibility(
            visible:false,
            child:PrimaryButton(buttonTxt: "Mark Attendance", buttonClick: () async {
              final now = DateTime.now();
              String formattedDate =
                  "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year} "
                  "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
              await attendanceViewModel.markAttendance(MarkAttendanceRequestModel(empid: employeeDataModel?.id ?? "", attendanceDate: formattedDate, latitude: attendanceViewModel.latitude.value.toString(), longitude: attendanceViewModel.longitude.value.toString(), geostatus: attendanceViewModel.geoStatus.value.toString(), reason: attendanceViewModel.remark.value, inserteddate: formattedDate),false,false,false);
            }),
          )
        ],),
      ),),
    );
  }
}

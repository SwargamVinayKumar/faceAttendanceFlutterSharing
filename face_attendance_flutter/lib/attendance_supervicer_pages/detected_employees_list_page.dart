import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/utils/app_styles.dart';
import 'package:face_attendance_flutter/view_model/attendance_view_model.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../components/employ_details_component.dart';
import '../person.dart';
import '../response_model/auth_response_model.dart';
import '../utils/custom_colors.dart';

class DetectedEmployeesListPage extends StatefulWidget {
  const DetectedEmployeesListPage({super.key});

  @override
  State<DetectedEmployeesListPage> createState() => _DetectedEmployeesListPageState();
}

class _DetectedEmployeesListPageState extends State<DetectedEmployeesListPage> {
  final authViewModel = Get.put(AuthViewModel());
  final attendanceViewModel = Get.put(AttendanceViewModel());

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: CustomColors.white,body:
    SafeArea(top:true,child:
    Stack(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Heading(buttonTxt: "Employees"),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
              child: SizedBox(width:200,child: Text("Detected Employees",textAlign: TextAlign.start,style: TextStyle(color: CustomColors.textColor,fontWeight: FontWeight.w700,fontSize: 20),)),
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
                  child: Obx(() => authViewModel.loginObserver.value.maybeWhen(
                      loading: () => Center(child: SizedBox(width: 50,height: 50,child: CircularProgressIndicator(color: CustomColors.primary,))),
                      success: (data){
                        final responseData = (data as LoginResponseModel);
                        final RxList<EmployeeDataModel> filteredEmployeeList = <EmployeeDataModel>[].obs;

                        filteredEmployeeList.value = responseData.employeeList
                            ?.where((employeeData) => attendanceViewModel.detectedEmployeesList
                            .map((data) => data.personnelId)
                            .contains(employeeData.id))
                            .toList() ?? [];

                        return filteredEmployeeList.isEmpty ?  SizedBox(height: MediaQuery.sizeOf(context).height * 0.8,width: double.infinity,child: Center(child: Text(textAlign: TextAlign.center,"Attendance Marked Successfully \n \n  Please Detect New Employee To Mark Attendance",style: TextStyle(fontSize: 18,color: CustomColors.primary,fontWeight: FontWeight.w700),),)) : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: filteredEmployeeList.length ?? 0,
                          itemBuilder: (context, index) {
                            final employeeDataModel = filteredEmployeeList[index];
                            return EmployDetailsComponent(employeeDataModel: employeeDataModel, enrollEmployee: responseData.supervisorEnrollment == "YES",optionForAttendance: true);
                          },
                        );
                      },
                      orElse: () => const SizedBox())
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20)
          ],),
        Obx(() => attendanceViewModel.markAttendanceObserver.value.maybeWhen(
          loading: (){
            return Container(width: double.infinity,height: double.infinity,color: CustomColors.gray.withOpacity(0.5),child: Center(child: IntrinsicHeight(
              child: Container(
                decoration: AppStyles.googleContainerStyle,
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(width: 30,height: 30,child: CircularProgressIndicator(color: CustomColors.primary,)),
                      const SizedBox(height: 20),
                      Text("Please Wait ...",style: TextStyle(color: CustomColors.black,fontWeight: FontWeight.w700,fontSize: 16),)
                    ],
                  ),
                ),
              ),
            )));
          },
            orElse: () => SizedBox()))
      ],
    )),
    );
  }
}

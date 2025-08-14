import 'package:face_attendance_flutter/components/employ_details_component.dart';
import 'package:face_attendance_flutter/components/primary_button.dart';
import 'package:face_attendance_flutter/pages/enroll_new_employee_page.dart';
import 'package:face_attendance_flutter/pages/face_attendance_page.dart';
import 'package:face_attendance_flutter/pages/mark_attendance_details.dart';
import 'package:face_attendance_flutter/request_model/auth_request_model.dart';
import 'package:face_attendance_flutter/response_model/auth_response_model.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:face_attendance_flutter/view_model/attendance_view_model.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/auth_utils.dart';
import '../utils/custom_colors.dart';
import '../utils/statefullwrapper.dart';


class EmployListTab extends StatefulWidget {
  final bool attendanceSupervisor;
  const EmployListTab({super.key, required this.attendanceSupervisor});

  @override
  State<EmployListTab> createState() => _EmployListTabState();
}

class _EmployListTabState extends State<EmployListTab> {
  final authViewModel = Get.put(AuthViewModel());
  final hivePreferenceManager = Get.put(HivePreferenceManager());

  Future<void> refresh() async{
    try{
      final request = await hivePreferenceManager.getValue("loginRequest");
      print(request);
      final requestModel = LoginRequestModel(mobileNumber: request['mobile_number'] as String, mobileDevice: request['mobile_device'] as String, mobileVersion: request['mobile_version'] as String, mobileAppVersion: request['mobile_appversion'] as String, employeeId: request['employee_id'] as String, imei: request['imei'] as String);
      print(requestModel);
      authViewModel.performLogin(requestModel, true);
    }
    catch(e){
      Get.snackbar("",e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onInit: () async {
        await authViewModel.fetchUserDetails();
        final listEmployees = await authViewModel.loadAllData('employee');
        print(listEmployees.length);
      },
      onStart: () async {
        final internetConnection = await AuthUtils.hasInternetConnection();
        authViewModel.internetConnection.value = internetConnection;
      },
      onEnd: (){

      },
      child: Scaffold(backgroundColor: CustomColors.white,body:
      SafeArea(top:true,child:
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
              child: SizedBox(width:200,child: Text("Employees",textAlign: TextAlign.start,style: TextStyle(color: CustomColors.textColor,fontWeight: FontWeight.w700,fontSize: 20),)),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
                child: Obx(() => authViewModel.loginObserver.value.maybeWhen(
                  loading: () => Center(child: SizedBox(width: 30,height: 30,child: CircularProgressIndicator(color: CustomColors.primary,))),
                  success: (data){
                    final responseData = (data as LoginResponseModel);
                    return RefreshIndicator(
                      onRefresh: () async {
                        await refresh();
                      },
                      child: ListView.builder(
                        itemCount: responseData.employeeList?.length ?? 0,
                        itemBuilder: (context, index) {
                          final employeeDataModel = responseData.employeeList?[index];
                          return EmployDetailsComponent(employeeDataModel: employeeDataModel, enrollEmployee: responseData.supervisorEnrollment == "YES");
                        },
                      ),
                    );
                  },
                    orElse: () => const SizedBox())
                ),
              ),
            ),
              Visibility(
                visible: false,
                child: PrimaryButton(buttonTxt: "Enroll New Employee", buttonClick: (){
                Get.to(() => const EnrollNewEmployeePage());
                }),
              )
          ],)),
      ),
    );
  }
}

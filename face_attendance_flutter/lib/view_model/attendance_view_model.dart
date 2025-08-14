
import 'dart:convert';


import 'package:face_attendance_flutter/api/attendance_api_provider.dart';
import 'package:face_attendance_flutter/request_model/attedance_request_model.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get/get.dart';

import '../api/api_result.dart';
import '../api/end_points.dart';


import '../person.dart';
import '../response_model/attendance_response_model.dart';
import '../utils/auth_utils.dart';
import '../utils/custom_colors.dart';
import '../utils/preference_manager.dart';


class AttendanceViewModel extends GetxController {
  final attendanceApiProvider = Get.put(AttendanceApiProvider());
  final authViewModel = Get.put(AuthViewModel());
  final markAttendanceObserver = const ApiResult<MarkAttendanceResponseModel>.init().obs;
  final attendanceObserver = const ApiResult<AttendanceResponseModel>.init().obs;

  final dateAttendanceObserver = const ApiResult<DateAttendanceResponseModel>.init().obs;
  // final employStatusObserver = const ApiResult<LoginResponseModel>.init().obs;

  final preferenceManager = Get.put(PreferenceManager());
  final hivePreferenceManager = Get.put(HivePreferenceManager());
  RxDouble latitude = 0.00.obs;
  RxDouble longitude = 0.00.obs;
  RxString geoStatus = "IN".obs;
  RxString remark = "testing".obs;
  RxInt pendingAttendanceCount = 0.obs;
  RxList<Person> detectedEmployeesList = <Person>[].obs;
  RxBool faceDetected = true.obs;
  String identifiedName = "";
  String identifiedPersonalId = "";
  String attendanceMarked = "";



  Future<void> markAttendance(MarkAttendanceRequestModel request,bool navigationBack,bool? homePage,bool isSSo) async {
    try{
      markAttendanceObserver.value = const ApiResult.loading();
      if(await authViewModel.isAutoTimeEnabled() == false){
        throw "Check Auto Date And Time Is Enabled";
      }
      final internetConnection = await AuthUtils.hasInternetConnection();
      authViewModel.internetConnection.value = internetConnection;
      if(internetConnection == false){
        await hivePreferenceManager.addAttendance(request,'pendingAttendanceStored');
        throw "Attendance Marked Successfully";
      }
      final pendingAttendance = await hivePreferenceManager.getAttendanceList('pendingAttendanceStored');
      pendingAttendanceCount.value = pendingAttendance.length;
      final String? validatorResponse = AuthUtils.validateRequestFields(['empid','attendance_date','latitude','longitude','geostatus','reason','inserteddate'], request.toJson());
      if(validatorResponse != null) throw validatorResponse;
      final now = DateTime.now();

      String formattedDate = "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year} "
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

      final modifiedRequest = request.copyWith(inserteddate:formattedDate);
      print(modifiedRequest);
      final response = await attendanceApiProvider.post(EndPoints.markAttendance,modifiedRequest.toJson());
      final body = response.body;
      if(response.isOk && body != null){
        final jsonData = jsonDecode(body);
        final responseData = MarkAttendanceResponseModel.fromJson(jsonData);
        if(responseData.status == "Success"){
          if(isSSo){
            await hivePreferenceManager.addAttendance(request,"ssoReportedData");
          }
          markAttendanceObserver.value = ApiResult.success(responseData);
          if(navigationBack == true && homePage == false){
            Future.delayed(const Duration(seconds: 2),() {
              Get.close(1);
            });
          }
          else if(navigationBack == false && homePage == false){
            final list = detectedEmployeesList.toList();
            list.removeWhere((data) => data.personnelId == request.empid);
            detectedEmployeesList.value = list;
            Get.snackbar("","Attendance Marked Successfully",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
          }
          else if(homePage == true){
            await hivePreferenceManager.removeAttendance(request,'pendingAttendanceStored');
            navigationBack == true ? Get.snackbar("","Pending Attendance Marked Successfully",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM): null;
          }
          return;
        }
        throw "Try Again";
      }
      throw "Try Again";
    }
    catch(e){
      Get.snackbar("", e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      if(navigationBack == true && homePage == false){
        Get.close(1);
      }
      markAttendanceObserver.value = ApiResult.error(e.toString());
    }
  }

  Future<void> fetchAttendance() async {
    try{
      attendanceObserver.value = const ApiResult.loading();
      if(await AuthUtils.hasInternetConnection() == false) throw "Check Your Internet Connection";
      final employeId = await preferenceManager.getValue("employeeId");
      var request = {"empid":employeId??""};
      final String? validatorResponse = AuthUtils.validateRequestFields(['empid'], request);
      if(validatorResponse != null) throw validatorResponse;
      final response = await attendanceApiProvider.post(EndPoints.fetchEmployeeAttendance,request);
      final body = response.body;
      if(response.isOk && body != null){
        final jsonData = jsonDecode(body);
        final responseData = AttendanceResponseModel.fromJson(jsonData);
        if(responseData.status == "Success"){
          attendanceObserver.value = ApiResult.success(responseData);
          return;
        }
        throw "${responseData.error}";
      }
      throw "Something went wrong";
    }
    catch(e){
      Get.snackbar("", e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      attendanceObserver.value = ApiResult.error(e.toString());
    }
  }

  Future<void> fetchDateLogins(String? date) async {
    try{
      dateAttendanceObserver.value = const ApiResult.loading();
      if(await AuthUtils.hasInternetConnection() == false) throw "Check Your Internet Connection";
      final employeId = await preferenceManager.getValue("employeeId");
      var request = {"attendance_date":date,"empid":employeId??""};
      final String? validatorResponse = AuthUtils.validateRequestFields(['empid','attendance_date'], request);
      if(validatorResponse != null) throw validatorResponse;
      final response = await attendanceApiProvider.post(EndPoints.dateAttendance,request);
      final body = response.body;
      if(response.isOk && body !=null){
        final responseData = DateAttendanceResponseModel.fromJson(body);
        if(responseData.Status == "Success"){
          dateAttendanceObserver.value = ApiResult.success(responseData);
          // preferenceManager.setValue("page",page);
          return;
        }
        throw "${responseData.Error}";
      }
      throw "Something went wrong";
    }
    catch(e){
      Get.snackbar("", e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      dateAttendanceObserver.value = ApiResult.error(e.toString());
    }
  }

}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:face_attendance_flutter/pages/update_version_screen.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:ntp/ntp.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:face_attendance_flutter/pages/change_password_page.dart';
import 'package:face_attendance_flutter/pages/enroll_screen_page.dart';
import 'package:face_attendance_flutter/pages/login_page.dart';
import 'package:face_attendance_flutter/pages/employee_main_page.dart';
import 'package:face_attendance_flutter/pages/mark_attendance_details.dart';
import 'package:face_attendance_flutter/pages/supervisor_main_page.dart';
import 'package:face_attendance_flutter/request_model/auth_request_model.dart';
import 'package:facesdk_plugin/facesdk_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get/get.dart';
import 'package:path_provider/path_provider.dart';
import '../api/api_provides.dart';
import '../api/api_result.dart';
import '../api/end_points.dart';


import '../api/version_api_provider.dart';
import '../person.dart';
import '../response_model/auth_response_model.dart';
import '../utils/auth_utils.dart';
import '../utils/custom_colors.dart';
import '../utils/firebase_notification.dart';
import '../utils/image_picker_controller.dart';
import '../utils/preference_manager.dart';
import 'dart:isolate';


class AuthViewModel extends GetxController {
  final entity = "Choose An Entity".obs;
  final apiProvider = Get.put(ApiProvider());
  final versionApiProvider = Get.put(VersionApiProvider());
  final loginObserver = const ApiResult<LoginResponseModel>.init().obs;
  final changePasswordObserver = const ApiResult<ChangePasswordResponseModel>.init().obs;

  final uploadEnrollmentObserver = const ApiResult<LoginResponseModel>.init().obs;

  final fetchEnrollmentsObserver = const ApiResult<FetchEnrollmentsResponseModel>.init().obs;

  final employStatusObserver = const ApiResult<LoginResponseModel>.init().obs;

  final _facesdkPlugin = FacesdkPlugin();
  final preferenceManager = Get.put(PreferenceManager());
  final hivePreferenceManager = Get.put(HivePreferenceManager());
  Rx<Position?> locationObserver = Rx<Position?>(null);
  RxBool internetConnection = true.obs;
  final platform = MethodChannel('com.analogicsfacial.pvvnl/developer_settings');


  Future<bool> validateVersion() async {
    final hasInternet = await AuthUtils.hasInternetConnection();
    final version = await AuthUtils.getAppVersion();
    try{
      if(hasInternet == true){
        final response = await versionApiProvider.post(EndPoints.employeeAttendanceVersion,{"version":version});
        final body = response.body;
        if(response.isOk && body !=null){
          final responseData = ValidVersionResponseModel.fromJson(body);
          if(responseData.status == 1){
            final jsonString = jsonEncode(responseData);
            await hivePreferenceManager.setValue("versionResponse",jsonString);
            if(!((responseData.data ?? []).contains(version))){
              return true;
            }
            return false;
          }
          throw "${responseData.message}";
        }
        throw "Something went wrong";
      }
      else {
        throw "No Internet";
      }
    }
    catch(e){
      final jsonString = await hivePreferenceManager.getValue("versionResponse");
      if(jsonString != null){
        final validVersionResponseModel = ValidVersionResponseModel.fromJson(jsonDecode(jsonString));
        if(!((validVersionResponseModel.data ?? []).contains(version))){
          return true;
        }
        return false;
      }
      else{
        return true;
      }
    }
  }




  Future<bool> isDeveloperOptionsEnabled() async {
    if (!Platform.isAndroid) return false;
    try {
      final bool result = await platform.invokeMethod('isDeveloperOptionsEnabled');
      return result;
    } on PlatformException catch (e) {
      print("Failed to get developer options: '${e.message}'.");
      return false;
    }
  }

  Future<bool> isUsbDebuggingEnabled() async {
    if (!Platform.isAndroid) return false;
    try {
      final bool result = await platform.invokeMethod('isUsbDebuggingEnabled');
      return result;
    } on PlatformException catch (e) {
      print("Failed to get USB debugging status: '${e.message}'.");
      return false;
    }
  }


  // Future<bool> isAutoTimeEnabled() async {
  //   if (!Platform.isAndroid) return true;
  //   try {
  //     final bool result = await platform.invokeMethod('isAutoTimeEnabled');
  //     return result;
  //   } on PlatformException {
  //     return false;
  //   }
  // }
  Future<bool> isAutoTimeEnabled() async {
    final internet = await AuthUtils.hasInternetConnection();
    internetConnection.value = internet;

    if (Platform.isAndroid) {
      try {
        final bool result = await platform.invokeMethod('isAutoTimeEnabled');
        return result;
      } on PlatformException {
        return false;
      }
    } else if (Platform.isIOS) {
      final prefs = await SharedPreferences.getInstance();

      try {
        if (internet) {
          DateTime? ntpTime;
          try {
            ntpTime = await NTP.now();
          } catch (e) {
            ntpTime = null;
          }

          if (ntpTime != null) {
            DateTime deviceTime = DateTime.now();
            int timeDifference = ntpTime.difference(deviceTime).inSeconds.abs();
            const int threshold = 60;
            bool isAuto = timeDifference <= threshold;
            await prefs.setString('savedTime', ntpTime.toString());
            return isAuto;
          } else {
            return false;
          }
        } else {
          final dateTimeString = prefs.getString('savedTime') ?? "";
          if (dateTimeString.isNotEmpty) {
            DateTime? savedTime = DateTime.tryParse(dateTimeString);
            if (savedTime != null) {
              DateTime deviceTime = DateTime.now();
              return deviceTime.isAfter(savedTime);
            }
          }
          return false;
        }
      } catch (e) {
        return false;
      }
    } else {
      return false;
    }
  }




  Future<void> fetchUserDetails() async {
    final jsonString = await hivePreferenceManager.getValue("userDetails");
    if(jsonString != null){
      final userModel = LoginResponseModel.fromJson(jsonDecode(jsonString));
      loginObserver.value = ApiResult.success(userModel);
    }
  }

  Future<void> performLogin(LoginRequestModel request,bool forRefresh) async {
    try{
      loginObserver.value = const ApiResult.loading();
      internetConnection.value = await AuthUtils.hasInternetConnection();
      if(internetConnection.value  == false) throw "Check Your Internet Connection";
      final String? validatorResponse = AuthUtils.validateRequestFields(['employee_id','mobile_number'], request.toJson());
      if(validatorResponse != null) throw validatorResponse;
      final response = await apiProvider.post(EndPoints.login,request.toJson());
      final body = response.body;
      if(response.isOk && body !=null){
         final responseData = LoginResponseModel.fromJson(body);
         if(responseData.status == "@ACK"){
           final jsonString = jsonEncode(responseData);
           await FireBaseNotification().subscribeToTopic(responseData.employeeId ?? "");
           await preferenceManager.setValue("employeeId",responseData.employeeId ?? "");
           await preferenceManager.setValue("entity", entity.value);
           await hivePreferenceManager.setValue("userDetails",jsonString);
           await hivePreferenceManager.setValue("loginRequest",request.toJson());
           if(forRefresh){
              await enrollEmployees(responseData.employeeList ?? []);
           }
           else{
             await pageNavigation(responseData);
           }
           loginObserver.value = ApiResult.success(responseData);
           return;
         }
         throw "${responseData.reason}";
      }
      throw "Something went wrong";
    }
    catch(e){
      Get.snackbar("",e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      loginObserver.value = ApiResult.error(e.toString());
    }
  }


  Future<Person?> detectPersonFace(String base64String,String name,String personnelId) async {
    try {
      Uint8List imageBytes;
      try {
        final newImageBytes = AuthUtils.decodeBase64Image(base64String);
        if(newImageBytes == null) {
          return null;
        }
        else{
          imageBytes = newImageBytes;
        }
      } catch (e) {
        return null;
      }

      Directory tempDir = await getTemporaryDirectory();
      String tempPath = '${tempDir.path}/temp_face.jpg';
      File tempFile = File(tempPath);

      await tempFile.writeAsBytes(imageBytes);

      if (!await tempFile.exists()) {
        Get.snackbar("","Temp file creation failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return null;
      }

      File rotatedImage;
      try {
        rotatedImage = await FlutterExifRotation.rotateImage(path: tempFile.path);
      } catch (e) {
        Get.snackbar("","Image rotation failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return null;
      }

      List<dynamic>? faces;
      try {
        faces = await _facesdkPlugin.extractFaces(rotatedImage.path);
      } catch (e) {
        Get.snackbar("","Face extraction failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return null;
      }

      if (faces == null || faces.isEmpty) {
        Get.snackbar("","No face detected!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return null;
      }

      if (faces.length > 1) {
        Get.snackbar("","MultiPle faces detected!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return null;
      }

      for(final face in faces){
        double maxSimilarity = -1;
        double maxLiveness = -1;
        String maxSimilarityName = "";
        String maxSimilarityId = "";
        var enrolledFace,identifiedPersonTemplates,identifiedFace;
        final personList = await loadAllData('person');
        final employeeList = await loadAllData('employee');
        final allEmployeeList = [...personList,...employeeList];
        print(employeeList.length);
        final prefs = await SharedPreferences.getInstance();
        String? livenessThreshold = prefs.getString("liveness_threshold");
        String? identifyThreshold = prefs.getString("identify_threshold");
        final _livenessThreshold = double.parse(livenessThreshold ?? "0.85");
        final _identifyThreshold = double.parse(identifyThreshold ?? "0.8");

        for (var person in allEmployeeList) {
          double similarity = await _facesdkPlugin.similarityCalculation(
              face['templates'], person.templates) ??
              -1;

          if (maxSimilarity < similarity) {
            maxSimilarity = similarity;
            maxSimilarityName = person.name ?? "";
            maxSimilarityId = person.personnelId ?? "";
            maxLiveness = face['liveness'];
            identifiedFace = face['faceJpg'];
            enrolledFace = person.faceJpg;
            identifiedPersonTemplates = person.templates;
          }
        }
        if (maxSimilarity > _identifyThreshold && maxLiveness > _livenessThreshold) {
          throw "This Face Is Already Enrolled As Name:${maxSimilarityName} Id:${maxSimilarityId}";
        }
      }

      Person person = Person(
        name: name,
        personnelId: personnelId,
        faceJpg: faces[0]['faceJpg'],
        templates: faces[0]['templates'],
      );

      return person;
    } catch (e) {
      print(e.toString());
      Get.snackbar("","${e.toString()}",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      return null;
    }
  }

  Future<bool> enrollPersonFace(String personnelId,String name,String base64String,bool isJE) async {
    try {
      Uint8List imageBytes;
      try {
        final newImageBytes = AuthUtils.decodeBase64Image(base64String);
        if(newImageBytes == null) {
          return false;
        }
        else{
          imageBytes = newImageBytes;
        }
      } catch (e) {
        return false;
      }

      Directory tempDir = await getTemporaryDirectory();
      String tempPath = '${tempDir.path}/temp_face.jpg';
      File tempFile = File(tempPath);

      await tempFile.writeAsBytes(imageBytes);

      if (!await tempFile.exists()) {
        Get.snackbar("","Temp file creation failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      File rotatedImage;
      try {
        rotatedImage = await FlutterExifRotation.rotateImage(path: tempFile.path);
      } catch (e) {
        Get.snackbar("","Image rotation failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      List<dynamic>? faces;
      try {
        faces = await _facesdkPlugin.extractFaces(rotatedImage.path);
      } catch (e) {
        Get.snackbar("","Face extraction failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      if (faces == null || faces.isEmpty) {
        Get.snackbar("","No face detected!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      if (faces.length > 1) {
        Get.snackbar("","MultiPle faces detected!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      if(isJE == true){
        for(final face in faces){
          double maxSimilarity = -1;
          double maxLiveness = -1;
          String maxSimilarityName = "";
          String maxSimilarityId = "";
          var enrolledFace,identifiedPersonTemplates,identifiedFace;
          final employeeList = await loadAllData('employee');
          print("employeeList");
          print(employeeList.length);
          final prefs = await SharedPreferences.getInstance();
          String? livenessThreshold = prefs.getString("liveness_threshold");
          String? identifyThreshold = prefs.getString("identify_threshold");
          final _livenessThreshold = double.parse(livenessThreshold ?? "0.85");
          final _identifyThreshold = double.parse(identifyThreshold ?? "0.8");

          for (var person in employeeList) {
            double similarity = await _facesdkPlugin.similarityCalculation(
                face['templates'], person.templates) ??
                -1;

            if (maxSimilarity < similarity) {
              maxSimilarity = similarity;
              maxSimilarityName = person.name ?? "";
              maxSimilarityId = person.personnelId ?? "";
              maxLiveness = face['liveness'];
              identifiedFace = face['faceJpg'];
              enrolledFace = person.faceJpg;
              identifiedPersonTemplates = person.templates;
            }
          }
          if (maxSimilarity > _identifyThreshold && maxLiveness > _livenessThreshold) {
            throw "This Face Is Already Enrolled As Name:${maxSimilarityName} Id:${maxSimilarityId}";
          }
        }
      }

      await deleteAllData('person');
      for (var face in faces) {
        Person person = Person(
          name: name,
          personnelId: personnelId,
          faceJpg: face['faceJpg'],
          templates: face['templates'],
        );
        await insertData('person',person);
      }

      // Fluttertoast.showToast(msg: "Person enrolled successfully!", backgroundColor: Colors.green);
      return true;
    } catch (e) {
      print(e.toString());
      Get.snackbar("","${e.toString()}",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  Future<bool> enrollSingleEmployee(String personnelId,String name,String base64String) async {
    try {
      Uint8List imageBytes;
      try {
        final newImageBytes = AuthUtils.decodeBase64Image(base64String);
        if(newImageBytes == null) {
          return false;
        }
        else{
          imageBytes = newImageBytes;
        }
      } catch (e) {
        return false;
      }

      Directory tempDir = await getTemporaryDirectory();
      String tempPath = '${tempDir.path}/temp_face.jpg';
      File tempFile = File(tempPath);

      await tempFile.writeAsBytes(imageBytes);

      if (!await tempFile.exists()) {
        Get.snackbar("","Temp file creation failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      File rotatedImage;
      try {
        rotatedImage = await FlutterExifRotation.rotateImage(path: tempFile.path);
      } catch (e) {
        Get.snackbar("","Image rotation failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      List<dynamic>? faces;
      try {
        faces = await _facesdkPlugin.extractFaces(rotatedImage.path);
      } catch (e) {
        Get.snackbar("","Face extraction failed!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      if (faces == null || faces.isEmpty) {
        Get.snackbar("","No face detected!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      if (faces.length > 1) {
        Get.snackbar("","MultiPle faces detected!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return false;
      }

      for (var face in faces) {
        Person person = Person(
          name: name,
          personnelId: personnelId,
          faceJpg: face['faceJpg'],
          templates: face['templates'],
        );
        await insertData('employee',person);
      }

      // Fluttertoast.showToast(msg: "Person enrolled successfully!", backgroundColor: Colors.green);
      return true;
    } catch (e) {
      print(e.toString());
      Get.snackbar("","${e.toString()}",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  Future<String?> enrollEmployees(List<EmployeeDataModel> employeeList) async {
    try {
      await deleteAllData('employee');
      for (final employee in employeeList) {
        Uint8List imageBytes;

        final newImageBytes = AuthUtils.decodeBase64Image(employee.template ?? "");
        if (newImageBytes == null) {
          continue;
        }
        imageBytes = newImageBytes;

        Directory tempDir = await getTemporaryDirectory();
        String tempPath = '${tempDir.path}/temp_face.jpg';
        File tempFile = File(tempPath);

        await tempFile.writeAsBytes(imageBytes);

        if (!await tempFile.exists()) {
          throw Exception("Temp file creation failed");
        }

        File rotatedImage;
        rotatedImage = await FlutterExifRotation.rotateImage(path: tempFile.path);

        List<dynamic>? faces = await _facesdkPlugin.extractFaces(rotatedImage.path);
        if (faces == null || faces.isEmpty) {
          throw Exception("No face detected");
        }
        if (faces.length > 1) {
          throw Exception("Multiple faces detected");
        }

        for (var face in faces) {
          Person person = Person(
            name: employee.name ?? "",
            personnelId: employee.id ?? "",
            faceJpg: face['faceJpg'],
            templates: face['templates'],
          );
          await insertData('employee', person);
        }
      }
      return null;
    } catch (error) {
      Get.snackbar("", error.toString(), backgroundColor: CustomColors.primary, colorText: CustomColors.white, snackPosition: SnackPosition.BOTTOM);
      return Future.error(error);
    }
  }






  // Future<bool> enrollPersonFace(String base64String) async {
  //   try {
  //     print("image1");
  //     final image = base64Decode(base64String.toString());
  //     print("image");
  //     print(image);
  //     Uint8List decodedBytes = base64Decode(base64String) as Uint8List;
  //
  //     File tempFile = File('${imageFile.path}_decoded.jpg');
  //     await tempFile.writeAsBytes(decodedBytes);
  //
  //     // Rotate the image
  //     var rotatedImage = await FlutterExifRotation.rotateImage(path: tempFile.path);
  //
  //     return true;
  //   } catch (e) {
  //     print("image2 ${e.toString()}");
  //     Fluttertoast.showToast(
  //         msg: "Error: ${e.toString()}",
  //         toastLength: Toast.LENGTH_SHORT,
  //         gravity: ToastGravity.BOTTOM,
  //         backgroundColor: Colors.red,
  //         textColor: Colors.white);
  //     return false;
  //   }
  // }


  Future<void> performChangePassword(ChangePasswordRequestModel request) async {
    try{
      changePasswordObserver.value = const ApiResult.loading();
      if(await AuthUtils.hasInternetConnection() == false) throw "Check Your Internet Connection";
      final String? validatorResponse = AuthUtils.validateRequestFields(['employeeId',"newPassword","oldPassword"], request.toJson());
      if(validatorResponse != null) throw validatorResponse;
      final response = await apiProvider.post(EndPoints.changePassword,request.toJson());
      final body = response.body;
      if(response.isOk && body !=null){
        final responseData = ChangePasswordResponseModel.fromJson(body);
        if(responseData.status == "@ACK"){
          changePasswordObserver.value = ApiResult.success(responseData);
          await preferenceManager.clearAll();
          await hivePreferenceManager.clearAll();
          Get.snackbar("","Password Changed Successfully",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
          Get.snackbar("","Logged out successfully!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
          // preferenceManager.setValue("page",page);
          Get.offAll(() => const LoginPage());
          return;
        }
        throw "${responseData.reason}";
      }
      throw "Something went wrong";
    }
    catch(e){
      Get.snackbar("",e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      changePasswordObserver.value = ApiResult.error(e.toString());
    }
  }


  Future<void> fetchEmployStatus(bool showSnackBar,bool isSSo) async {
    try{
      employStatusObserver.value = const ApiResult.loading();
      if(await AuthUtils.hasInternetConnection() == false) throw "Check Your Internet Connection";
      final employeId = await preferenceManager.getValue("employeeId");
      final request = FetchEmployeeStatusRequestModel(employeeId: employeId);
      final String? validatorResponse = AuthUtils.validateRequestFields(['employee_id'], request.toJson());
      if(validatorResponse != null) throw validatorResponse;
      final response = await apiProvider.post(EndPoints.fetchEmployStatus,request.toJson());
      final body = response.body;
      if(response.isOk && body !=null){
        // String jsonString = await rootBundle.loadString('assets/testing.json');
        // final Map<String, dynamic> testingBody = jsonDecode(jsonString);
        final responseData = LoginResponseModel.fromJson(body);
        if(responseData.status == "@ACK"){
          final savedResponse = await hivePreferenceManager.getValue("userDetails");
          final savedResponseData = LoginResponseModel.fromJson(jsonDecode(savedResponse));
          final updatedResponse = savedResponseData.copyWith(takeAttendance:responseData.takeAttendance,locationList:responseData.locationList,timings:responseData.timings,cameraMode:responseData.cameraMode,livenessScore: responseData.livenessScore,versionNumber: responseData.versionNumber);
          final jsonString = jsonEncode(updatedResponse.toJson());
          await hivePreferenceManager.setValue("userDetails",jsonString);
          await fetchUserDetails();
          employStatusObserver.value = ApiResult.success(responseData);
          if(responseData.timings != null){
            tz.initializeTimeZones();
            FireBaseNotification().stopAlarmNotification(1);
            FireBaseNotification().scheduleDailyAlarmNotification(
              id: 1,
              title: "Attendance Reminder",
              body: "Please mark your attendance on time. If you have already done so, kindly ignore this message.",
              timeOfDay:  TimeOfDay(hour: int.tryParse(responseData.timings?.inTime?.split(":").first ?? "9") ?? 9 , minute: int.tryParse(responseData.timings?.allowedInMinutes ?? "30") ?? 30),
            );
          }
          // Example: schedule alarm 1 minute from now

          if(showSnackBar == false) return;
          if(isSSo == true){
            Get.to(() => const MarkAttendanceDetails(isSSo: true));
            return;
          }
          if(responseData.takeAttendance == "yes" && isSSo == false){
            Get.to(() => const MarkAttendanceDetails(isSSo: false));
            return;
          }
          Get.snackbar("",responseData.reason?.isEmpty == true ? "Please Contact Administration officer to verify" : "${responseData.reason}",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
          // preferenceManager.setValue("page",page);
          // Get.to(() => OtpVerificationPage(mobileNumber: request.mobile));
          return;
        }
        throw "${responseData.reason}";
      }
      throw "Something went wrong";
    }
    catch(e){
      if(showSnackBar == true){
        Get.snackbar("", e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      }
      employStatusObserver.value = ApiResult.error(e.toString());
    }
  }

  Future<void> performFetchEnrollments() async{
    try{
      fetchEnrollmentsObserver.value = const ApiResult.loading();
      if(await AuthUtils.hasInternetConnection() == false) throw "Check Your Internet Connection";
      final employeeId = await preferenceManager.getValue("employeeId");
      final request = FetchEmployeeStatusRequestModel(employeeId: employeeId);
      final String? validatorResponse = AuthUtils.validateRequestFields(['employeeId'],request.toJson());
      if(validatorResponse != null) throw validatorResponse;
      final response = await apiProvider.post(EndPoints.fetchEnrollments,request.toJson());
      final body = response.body;
      if(response.isOk && body !=null){
        final responseData = FetchEnrollmentsResponseModel.fromJson(body);
        if(responseData.status == "@ACK"){
          // preferenceManager.setValue("page",page);
          final jsonString = jsonEncode(responseData.toJson());
          await hivePreferenceManager.setValue("attendanceResponse",jsonString);
          fetchEnrollmentsObserver.value = ApiResult.success(responseData);
          // final jsonString = await preferenceManager.getValue("userDetails");
          // Get.snackbar("","Person Enrolled Successfully",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
          // Get.close(1);
          return;
        }
        throw "${responseData.reason}";
      }
      throw "Something went wrong";
    }
    catch(e){
      Get.snackbar("", e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      fetchEnrollmentsObserver.value = ApiResult.error(e.toString());
    }
  }


  Future<void> performUploadEnrollment(UploadEnrollmentRequestModel request,bool selfEnrollment,String name,Person? employeeFace) async{
    try{
      uploadEnrollmentObserver.value = const ApiResult.loading();
      if(await AuthUtils.hasInternetConnection() == false) throw "Check Your Internet Connection";
      final String? validatorResponse = AuthUtils.validateRequestFields(['employeeId','faceTemplate','idTemplate'], request.toJson());
      if(validatorResponse != null) throw validatorResponse;
      final response = await apiProvider.post(EndPoints.uploadEnrollment,request.toJson());
      final body = response.body;
      if(response.isOk && body !=null){
        final responseData = LoginResponseModel.fromJson(body);
        if(responseData.status == "@ACK"){
          // preferenceManager.setValue("page",page);
          if(selfEnrollment == true){
            final jsonString = await hivePreferenceManager.getValue("userDetails");
            if(jsonString != null){
              final responseData = LoginResponseModel.fromJson(jsonDecode(jsonString));
              final savedResponse = await hivePreferenceManager.getValue("userDetails");
              final savedResponseData = LoginResponseModel.fromJson(jsonDecode(savedResponse));
              final updatedResponse = savedResponseData.copyWith(employeeTemplate: request.faceTemplate,employeePhoto: request.faceTemplate);
              final updatedUserDetails = jsonEncode(updatedResponse.toJson());
              await hivePreferenceManager.setValue("userDetails",updatedUserDetails);
              Get.snackbar("","Person Enrolled",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
              Get.offAll(() => responseData.employeeType == "Supervisor"  ? const SupervisorMainPage(attendanceSupervisor:true) : responseData.employeeType == "Employee" && responseData.supervisorEnrollment == "YES" ? const SupervisorMainPage(attendanceSupervisor: false) :const EmployeeMainPage());
            }
            else{
              await enrollSingleEmployee(request.employeeId,name,request.faceTemplate);
              Get.offAll(() => const LoginPage());
            }
          }
          else if(selfEnrollment == false && employeeFace != null) {
              await insertData('employee', employeeFace);
              final savedResponse = await hivePreferenceManager.getValue("userDetails");
              final savedResponseData = LoginResponseModel.fromJson(jsonDecode(savedResponse));
              final employeeList = savedResponseData.employeeList?.toList() ?? List.empty();
              final index =  employeeList.indexWhere((employeeData) => employeeData.id == request.employeeId);
              if(index == -1) throw "Invalid Employee Id";
              employeeList[index] = employeeList[index].copyWith(
                template: request.faceTemplate,
                photo: request.idTemplate,
              );
              final updatedResponse = savedResponseData.copyWith(employeeList: employeeList);
              final jsonString = jsonEncode(updatedResponse.toJson());
              await hivePreferenceManager.setValue("userDetails",jsonString);
              loginObserver.value = ApiResult.success(updatedResponse);
              Get.snackbar("","Person Enrolled",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
              Get.close(1);
          }
          uploadEnrollmentObserver.value = ApiResult.success(responseData);
          return;
        }
        throw "${responseData.reason}";
      }
      throw "Something went wrong";
    }
    catch(e){
      Get.snackbar("", e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      uploadEnrollmentObserver.value = ApiResult.error(e.toString());
    }
  }


  // Future<File> getCorrectedFile(File file) async {
  //   final bytes = await file.readAsBytes();
  //   img.Image? image = img.decodeImage(bytes);
  //
  //   if (image != null) {
  //     final fixedImage = img.bakeOrientation(image); // Fix orientation
  //
  //     List<int> encodedBytes = img.encodeJpg(fixedImage, quality: 100); // Encode back to JPG
  //     return file..writeAsBytesSync(encodedBytes);
  //   }
  //   return file;
  // }

  //
  // Future<String> getCorrectBase64(File file) async {
  //   return await compute(_processImage, file.readAsBytesSync());
  // }
  //
  // String _processImage(Uint8List bytes) {
  //   img.Image? image = img.decodeImage(bytes);
  //
  //   if (image != null) {
  //     final img.Image fixedImage = img.bakeOrientation(image);
  //
  //     int quality = 100;
  //     List<int> encodedBytes = img.encodeJpg(fixedImage, quality: quality);
  //
  //     // while (encodedBytes.length > 200 * 1024 && quality > 10) {
  //     //   quality -= 5;
  //     //   encodedBytes = img.encodeJpg(fixedImage, quality: quality);
  //     // }
  //
  //     return base64Encode(encodedBytes);
  //   }
  //
  //   return base64Encode(bytes);
  // }



//   Future<String> getCorrectBase64(File file) async {
//     final bytes = await file.readAsBytes(); // Read bytes before sending to isolate
//     return await Isolate.run(() => _compressImage(bytes)); // Process in isolate
//   }
//
// // Background function (runs inside isolate)
//   String _compressImage(Uint8List bytes) {
//     img.Image? image = img.decodeImage(bytes);
//
//     if (image != null) {
//       final fixedImage = img.bakeOrientation(image);
//
//       int quality = 100;
//       List<int> encodedBytes = img.encodeJpg(fixedImage, quality: quality);
//
//       // while (encodedBytes.length > 200 * 1024 && quality > 10) {
//       //   quality -= 5;
//       //   encodedBytes = img.encodeJpg(fixedImage, quality: quality);
//       // }
//
//       return base64Encode(encodedBytes);
//     }
//
//     return base64Encode(bytes);
//   }


  // Future<String> getCorrectBase64(File file) async {
  //   final List<int> bytes = await file.readAsBytes();
  //
  //   return Future.delayed(Duration(seconds: 5), () { // Defer execution
  //     return _processImage(bytes);
  //   });
  // }
  //
  // String _processImage(List<int> bytes) {
  //   final img.Image? image = img.decodeImage(Uint8List.fromList(bytes));
  //
  //   if (image != null) {
  //     final img.Image fixedImage = img.bakeOrientation(image);
  //
  //     int quality = 100;
  //     List<int> encodedBytes = img.encodeJpg(fixedImage, quality: quality);
  //
  //     while (encodedBytes.length > 200 * 1024 && quality > 10) {
  //       quality -= 5;
  //       encodedBytes = img.encodeJpg(fixedImage, quality: quality);
  //     }
  //
  //     return base64Encode(encodedBytes);
  //   }
  //
  //   return base64Encode(bytes);
  // }





  // Future<String> getCorrectBase64(File file) async {
  //   final bytes = await file.readAsBytes();
  //   img.Image? image = img.decodeImage(bytes);
  //
  //   if (image != null) {
  //     final fixedImage = img.bakeOrientation(image);
  //
  //     int quality = 100;
  //     List<int> encodedBytes = img.encodeJpg(fixedImage, quality: quality);
  //
  //     return base64Encode(encodedBytes);
  //   }
  //
  //   return base64Encode(bytes);
  // }





  //
  // Future<String> getCorrectBase64(File file) async {
  //   final bytes = await file.readAsBytes();
  //   img.Image? image = img.decodeImage(bytes);
  //
  //   if (image != null) {
  //     final fixedImage =  img.bakeOrientation(image);
  //
  //     int quality = 100;
  //     List<int> encodedBytes =  img.encodeJpg(fixedImage, quality: quality);
  //
  //     while (encodedBytes.length > 200 * 1024 && quality > 10) {
  //       quality -= 5;
  //       encodedBytes =  img.encodeJpg(fixedImage, quality: quality);
  //     }
  //
  //     return  base64Encode(encodedBytes);
  //   }
  //
  //   return  base64Encode(bytes);
  // }





  // Future<String?> compressImage(Uint8List bytes) async {
  //   return await compute(_compressInBackground, bytes);
  // }
  //
  // /// Background isolate function
  // String? _compressInBackground(Uint8List bytes) {
  //   img.Image? image = img.decodeImage(bytes);
  //   if (image != null) {
  //     final fixedImage = img.bakeOrientation(image);
  //
  //     int quality = 100;
  //     List<int> encodedBytes = img.encodeJpg(fixedImage, quality: quality);
  //
  //     while (encodedBytes.length > 200 * 1024 && quality > 10) {
  //       quality -= 5;
  //       encodedBytes = img.encodeJpg(fixedImage, quality: quality);
  //     }
  //
  //     return base64Encode(encodedBytes);
  //   }
  //   return null;
  // }


  Future<Database> createDB() async {
    final database = openDatabase(
      join(await getDatabasesPath(), 'face.db'),
      version: 2, // Increase the version number
      onCreate: (db, version) {
        db.execute(
          'CREATE TABLE person(name TEXT, personnelId TEXT, faceJpg BLOB, templates BLOB)',
        );
        db.execute(
          'CREATE TABLE employee(name TEXT, personnelId TEXT, faceJpg BLOB, templates BLOB)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) {
        if (oldVersion < 2) {
          db.execute(
            'CREATE TABLE employee(name TEXT, personnelId TEXT, faceJpg BLOB, templates BLOB)',
          );
        }
      },
    );
    return database;
  }


  Future<bool> tableExists(String tableName) async {
    final db = await createDB();
    var result = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName'");
    return result.isNotEmpty;
  }

  Future<void> insertData(String tableName, Person person) async {
    final db = await createDB();
    await db.insert(
      tableName,
      person.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAllData(String tableName) async {
    final db = await createDB();
    await db.delete(tableName);
  }

  Future<List<Person>> loadAllData(String tableName) async {
    try {
      final db = await createDB();
      final List<Map<String, dynamic>> maps = await db.query(tableName);
      return List.generate(maps.length, (i) {
        return Person.fromMap(maps[i]);
      });
    } catch (e) {
      return [];
    }
  }

  Future<void> pageNavigation(LoginResponseModel responseData) async {
    if(responseData.supervisorEnrollment == "YES" || responseData.employeeType == "Supervisor"){
      final employeeTemplates = await loadAllData('employee');
      if(employeeTemplates.isEmpty){
        final enrollingError = await enrollEmployees(responseData.employeeList ?? []);
        if(enrollingError != null) return;
      }
    }
    if(responseData.passwordUpdated == "yes"){
      Get.offAll(() => ChangePasswordPage(heading:false,employeeId:responseData.employeeId,password:"dcxaxs"));
    }
    else if(responseData.selfEnrollment == "yes" && responseData.employeeType == "Employee"){
      final enrolled = await enrollPersonFace(responseData.employeeId ?? "",responseData.employeeName ?? "",responseData.employeeTemplate ?? "",responseData.supervisorEnrollment == "YES");
      if(enrolled == true){
        Get.offAll(() => responseData.supervisorEnrollment == "YES" ? const SupervisorMainPage(attendanceSupervisor: false) :const EmployeeMainPage());
      }
      else{
        Get.offAll(() => EnrollScreenPage(employId:responseData.employeeId ?? "", employName: responseData.employeeName ?? "", isJE:responseData.supervisorEnrollment == "YES"));
      }
    }
    else if(responseData.selfEnrollment == "no" && responseData.employeeType == "Employee"){
      final faceTemplate = await loadAllData('person');
      if(faceTemplate.isEmpty){
        final enrolled = await enrollPersonFace(responseData.employeeId ?? "",responseData.employeeName ?? "",responseData.employeeTemplate ?? "",responseData.supervisorEnrollment == "YES");
        if(enrolled == true){
          Get.offAll(() => responseData.supervisorEnrollment == "YES" ? const SupervisorMainPage(attendanceSupervisor: false) :const EmployeeMainPage());
        }
        else{
          Get.offAll(() => EnrollScreenPage(employId:responseData.employeeId ?? "", employName: responseData.employeeName ?? "",isJE: responseData.supervisorEnrollment == "YES"));
        }
      }
      else{
        Get.offAll(() => responseData.supervisorEnrollment == "YES" ? const SupervisorMainPage(attendanceSupervisor: false) :const EmployeeMainPage());
      }
    }
    else if(responseData.employeeType == "Supervisor"){
      await enrollPersonFace(responseData.employeeId ?? "",responseData.employeeName ?? "",responseData.employeeTemplate ?? "",false);
      Get.offAll(() => const SupervisorMainPage(attendanceSupervisor:true));
    }
    else{
      Get.offAll(() => const LoginPage());
    }
  }


  Future<Position?> fetchCurrentLocation() async {
    await Geolocator.requestPermission();
    LocationPermission locationPermission = await Geolocator.checkPermission();
    if (locationPermission == LocationPermission.denied) return null;
    final position = await Geolocator.getCurrentPosition();
    locationObserver.value = position;
    return position;
  }

}
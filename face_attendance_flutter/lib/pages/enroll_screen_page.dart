import 'dart:convert';
import 'dart:io';
import 'package:face_attendance_flutter/components/custom_logo.dart';
import 'package:face_attendance_flutter/components/label_value_txt.dart';
import 'package:face_attendance_flutter/components/primary_button.dart';
import 'package:face_attendance_flutter/response_model/auth_response_model.dart';
import 'package:face_attendance_flutter/utils/app_styles.dart';
import 'package:face_attendance_flutter/utils/auth_utils.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../api/api_result.dart';
import '../components/custom_edit_txt.dart';
import '../components/custom_progress_bar.dart';
import '../request_model/auth_request_model.dart';
import '../utils/custom_colors.dart';
import 'package:get/get.dart';
import '../utils/image_picker_controller.dart';
import '../utils/preference_manager.dart';
import '../view_model/auth_view_model.dart';
import 'dart:async';

import 'login_page.dart';


class EnrollScreenPage extends StatefulWidget {
  final String? employId;
  final String? employName;
  final bool isJE;
  const EnrollScreenPage({super.key,required this.employId,required this.employName,required this.isJE});

  @override
  State<EnrollScreenPage> createState() => _EnrollScreenPageState();
}

class _EnrollScreenPageState extends State<EnrollScreenPage> {
  final authViewModel = Get.put(AuthViewModel());
  final preferenceManager = Get.put(PreferenceManager());

  final hlImageController = Get.put(ImagePickerControllerComponent());
  final TextEditingController remarkController = TextEditingController();
  final hivePreferenceManager = Get.put(HivePreferenceManager());


  Uint8List? imageBytes = null;
  Uint8List? rotationImageByte = null;

  RxString faceTemplateImage = "".obs;
  RxString idTemplateImage = "".obs;

  String? base64String;
  bool isLoading = false;

  void chooseOptionsDialog(){
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text("Choose Option",style: TextStyle(fontSize: 18,fontWeight: FontWeight.w800,color: CustomColors.primary)),
                Divider(),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () async {
                    bool hasPermission = await hlImageController.requestCameraPermission();
                    if (!hasPermission) {
                      Get.snackbar(
                        "",
                        "Camera Permission Is Required",
                        backgroundColor: CustomColors.primary,
                        colorText: CustomColors.white,
                        snackPosition: SnackPosition.BOTTOM,
                      );
                      return;
                    }

                    final XFile? capturedFile = await ImagePicker().pickImage(
                      source: ImageSource.camera,
                      preferredCameraDevice: CameraDevice.rear,
                    );
                    if (capturedFile == null) return;
                    File file = File(capturedFile.path);
                    hlImageController.uploadingFile.value = file;
                    Get.back();
                  },
                  child: Row(
                    children: [
                      Icon(Icons.camera,size: 20,color: CustomColors.textColor,),const SizedBox(width: 20),
                      Text("Camera",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () async {
                    final selectedImageFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                    Get.back();
                    if (selectedImageFile == null) return;
                    File file = File(selectedImageFile.path);
                    hlImageController.uploadingFile.value = file;
                  },
                  child: Row(
                    children: [
                      Icon(Icons.image,size: 20,color: CustomColors.textColor,),SizedBox(width: 20),
                      Text("Gallery",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onInit: () async {
        await authViewModel.fetchUserDetails();
        // authViewModel.fetchEmployStatus(FetchEmployeeStatusRequestModel(employeeId: widget.employId ?? ""));
      },
      child: Scaffold(
        backgroundColor: CustomColors.white,
          body:
      SafeArea(top:true,child:
      Stack(
        children: [
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(),
                        IconButton(onPressed: () async {
                          await authViewModel.deleteAllData('person');
                          await authViewModel.deleteAllData('employee');
                          await preferenceManager.clearAll();
                          await hivePreferenceManager.clearAll();
                          Get.snackbar("","Logged out successfully!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                          Get.offAll(() => const LoginPage());
                        }, icon: const Icon(Icons.logout))
                      ],),
                    const SizedBox(height: 20), const CustomLogo(height: 80, width: double.infinity),
                const SizedBox(height: 20),
                Text("Employee Details",style: TextStyle(fontSize: 20,color: CustomColors.black,fontWeight: FontWeight.w700)),
                Obx(() => authViewModel.loginObserver.value.maybeWhen(
                  success: (response){
                    final data = (response as LoginResponseModel);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      LabelValueTxt(label: "Employee Name", value: data.employeeName ?? ""),
                      LabelValueTxt(label: "Personnel Id", value: data.employeeId),
                      LabelValueTxt(label: "Designation", value: data.employeeDesignation),
                      LabelValueTxt(label: "Department", value: data.employeeDepartment),
                      LabelValueTxt(label: "Personnel Area", value: data.personnelArea),
                      LabelValueTxt(label: "Personnel Sub Area", value: data.personnelSubArea),
                      const LabelValueTxt(label: "Enrollment Status", value: "Not Enrolled"),
                      const SizedBox(height: 50),
                      Text("Upload An Id Proof",style: TextStyle(fontSize: 18,color: CustomColors.black,fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Obx(() =>
                          GestureDetector(
                            onTap: () {
                              chooseOptionsDialog();
                              // hlImageController.openPicker(MediaType.image);
                            },
                            child: hlImageController.uploadingFile.value.path.isNotEmpty ? SizedBox(
                                width: double.infinity,
                                height: 250,
                                child: Image.file(File(hlImageController.uploadingFile.value.path),fit:BoxFit.contain))  : Container(
                                height: 100,
                                width: double.infinity,
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(15),color: CustomColors.primary.withOpacity(0.5)),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(width:50,height: 50,child: Image.asset("assets/images/upload.png")),
                                    const SizedBox(width: 10,),
                                    SizedBox(width: 200,child: Text("ID Card/Driving License Voter Id /Aadhar Card",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w600)))
                                  ],
                                )),
                          ),
                      ),
                      const SizedBox(height: 20),
                      Text("Enroll Employee",style: TextStyle(fontSize: 18,color: CustomColors.black,fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      Obx(() =>
                          GestureDetector(
                            onTap: ()  async {

                              bool hasPermission = await hlImageController.requestCameraPermission();
                              if (!hasPermission) {
                                Get.snackbar(
                                  "",
                                  "Camera Permission Is Required",
                                  backgroundColor: CustomColors.primary,
                                  colorText: CustomColors.white,
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                                return;
                              }

                              final XFile? capturedFile = await ImagePicker().pickImage(
                                source: ImageSource.camera,
                                preferredCameraDevice: CameraDevice.rear,
                              );
                              if (capturedFile == null) return;
                              File file = File(capturedFile.path);
                              hlImageController.cameraFile.value = file;
                              // Get.to(() => CameraPage(label: 'Camera', onbackClick: () { Get.back();},onSubmit: () {
                              //   Get.back();
                              // }));
                            },
                            child: hlImageController.cameraFile.value.path.isNotEmpty ? SizedBox(
                                width: double.infinity,
                                height: 250,
                                child: Image.file(File(hlImageController.cameraFile.value.path),fit: BoxFit.contain))  : Container(
                                height: 100,
                                width: double.infinity,
                                decoration: BoxDecoration(borderRadius: BorderRadius.circular(15),color: CustomColors.primary.withOpacity(0.5)),
                                child: Center(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      SizedBox(width:50,height: 50,child: Image.asset("assets/images/mark_attendance.png")),
                                      const SizedBox(width: 10,),
                                      SizedBox(width: 200,child: Text("Take a Selfie And Enroll ",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w600)))
                                    ],
                                  ),
                                )),
                          ),
                      ),
                      CustomEditTxt(controller: remarkController, label: "Enter Remark", hint: "Enter Your Remark"),
                      const SizedBox(height: 50),
                      Obx(() => authViewModel.uploadEnrollmentObserver.value.maybeWhen(
                        loading: () => const CustomProgressBar(),
                        orElse: () => PrimaryButton(
                          buttonTxt: "Submit",
                          buttonClick: () async {
                            if (remarkController.text.trim().isEmpty) {
                              Get.snackbar(
                                "",
                                "Remark Should Not Be Empty",
                                backgroundColor: CustomColors.primary,
                                colorText: CustomColors.white,
                                snackPosition: SnackPosition.BOTTOM,
                              );
                              return;
                            }
                            if (hlImageController.uploadingFile.value.path.isEmpty || hlImageController.cameraFile.value.path.isEmpty) {
                              Get.snackbar(
                                "",
                                hlImageController.uploadingFile.value.path.isEmpty ? "Upload IDProof" : "Upload Image",
                                backgroundColor: CustomColors.primary,
                                colorText: CustomColors.white,
                                snackPosition: SnackPosition.BOTTOM,
                              );
                              return;
                            }

                            authViewModel.uploadEnrollmentObserver.value = const ApiResult.loading();

                            try {
                              final String idTemplate = await AuthUtils.compressFile(hlImageController.uploadingFile.value);
                              final String rotationImage = await AuthUtils.compressFile(hlImageController.cameraFile.value);

                              final enrolled = await authViewModel.enrollPersonFace(widget.employId ?? "",widget.employName ?? "", rotationImage,widget.isJE);
                              if (!enrolled) {
                                authViewModel.uploadEnrollmentObserver.value = const ApiResult.init();
                                return;
                              }

                              final request = UploadEnrollmentRequestModel(
                                employeeId: widget.employId ?? "",
                                faceTemplate: rotationImage,
                                idTemplate: idTemplate,
                              );

                              await authViewModel.performUploadEnrollment(request,true,"",null);
                            } catch (e) {
                              authViewModel.uploadEnrollmentObserver.value = const ApiResult.init();
                            }
                          },
                        ),
                      ))
                    ],);
                  },
                    orElse: () => const Column(children: [
                      LabelValueTxt(label: "Employee Name", value: ""),
                      LabelValueTxt(label: "Personnel Id", value: ""),
                      LabelValueTxt(label: "Designation", value: ""),
                      LabelValueTxt(label: "Department", value: ""),
                      LabelValueTxt(label: "Personnel Area", value: ""),
                      LabelValueTxt(label: "Personnel Sub Area", value:""),
                      LabelValueTxt(label: "Enrollment Status", value:"")
                    ],))
                )]),
            ),
          ),
          Obx(() => authViewModel.uploadEnrollmentObserver.value.maybeWhen(
              loading: () =>  Container(width: double.infinity,height: double.infinity,color: CustomColors.gray.withOpacity(0.5),child: Center(child: IntrinsicHeight(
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
              ))),
              orElse: () => SizedBox()))
        ],
      ))),
    );
  }




  // Future<String> getCorrectBase64(File file) async {
  //   final bytes = await file.readAsBytes();
  //   return compute(_processImage, bytes);
  // }
  //
  // String _processImage(Uint8List bytes) {
  //   img.Image? image = img.decodeImage(bytes);
  //
  //   if (image != null) {
  //     final fixedImage =  img.bakeOrientation(image);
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




  String getFileSize(Uint8List imageBytes) {
    int bytes = imageBytes.lengthInBytes;
    double kb = bytes / 1024;
    double mb = kb / 1024;
    if (mb >= 1) {
      return "${mb.toStringAsFixed(2)} MB";
    } else {
      return "${kb.toStringAsFixed(2)} KB";
    }
  }

  void printLongString(String str) {
    final int chunkSize = 1000;
    for (int i = 0; i < str.length; i += chunkSize) {
      print(str.substring(i, i + chunkSize > str.length ? str.length : i + chunkSize));
    }
  }


}

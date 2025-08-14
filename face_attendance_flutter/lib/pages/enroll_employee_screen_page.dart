import 'dart:io';

import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/response_model/auth_response_model.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hl_image_picker/hl_image_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../api/api_result.dart';
import '../components/custom_edit_txt.dart';
import '../components/custom_logo.dart';
import '../components/custom_progress_bar.dart';
import '../components/label_value_txt.dart';
import '../components/primary_button.dart';
import '../request_model/auth_request_model.dart';
import '../utils/app_styles.dart';
import '../utils/auth_utils.dart';
import '../utils/custom_colors.dart';
import '../utils/image_picker_controller.dart';
import '../utils/preference_manager.dart';
import '../view_model/auth_view_model.dart';

class EnrollEmployeeScreenPage extends StatefulWidget {
  final EmployeeDataModel? employeeDataModel;
  const EnrollEmployeeScreenPage({super.key, required this.employeeDataModel});

  @override
  State<EnrollEmployeeScreenPage> createState() => _EnrollEmployeeScreenPageState();
}

class _EnrollEmployeeScreenPageState extends State<EnrollEmployeeScreenPage> {
  final authViewModel = Get.put(AuthViewModel());
  final preferenceManager = Get.put(PreferenceManager());

  final hlImageController = Get.put(ImagePickerControllerComponent());
  final TextEditingController remarkController = TextEditingController();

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
                const Divider(),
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
                      Icon(Icons.camera,size: 20,color: CustomColors.textColor,),SizedBox(width: 20),
                      Text("Camera",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () async {
                    final selectedImageFile = await ImagePicker().pickImage(source: ImageSource.gallery);
                    print("Image Value Path");
                    print(selectedImageFile?.path);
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
      onInit: (){
        hlImageController.uploadingFile.value = File('');
        hlImageController.cameraFile.value = File('');
      },
      child: Scaffold(
          backgroundColor: CustomColors.white,
          body:
          SafeArea(top:true,child:
          Stack(
            children: [
              Column(
                children: [
                  const Heading(buttonTxt: "Enrollment Page"),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 20), const CustomLogo(height: 80, width: double.infinity),
                              const SizedBox(height: 20),
                              Text("Employee Details",style: TextStyle(fontSize: 20,color: CustomColors.black,fontWeight: FontWeight.w700)),
                              const SizedBox(height: 20),
                              LabelValueTxt(label: "Employee Name", value: widget.employeeDataModel?.name ?? ""),
                              LabelValueTxt(label: "Personnel Id", value: widget.employeeDataModel?.id ?? ""),
                              LabelValueTxt(label: "Department Name", value: widget.employeeDataModel?.departmentName),
                              LabelValueTxt(label: "Designation", value: widget.employeeDataModel?.designation ?? ""),
                              LabelValueTxt(label: "Sub Station", value: widget.employeeDataModel?.subStation ?? ""),
                              LabelValueTxt(label: "Sub Division", value: widget.employeeDataModel?.subDivision ?? ""),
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
                                        child: Image.file(File(hlImageController.uploadingFile.value.path),fit: BoxFit.contain))  : Container(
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
                                      // await hlImageController.captureSelfie();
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
                      
                                      final faceDetected = await authViewModel.detectPersonFace(rotationImage,widget.employeeDataModel?.name ?? "",widget.employeeDataModel?.id ?? "");
                                      if (faceDetected == null) {
                                        authViewModel.uploadEnrollmentObserver.value = const ApiResult.init();
                                        return;
                                      }

                                      final request = UploadEnrollmentRequestModel(
                                        employeeId: widget.employeeDataModel?.id ?? "",
                                        faceTemplate: rotationImage,
                                        idTemplate: idTemplate,
                                      );
                      
                                      await authViewModel.performUploadEnrollment(request,false,widget.employeeDataModel?.name ?? "",faceDetected);
                                    } catch (e) {
                                      authViewModel.uploadEnrollmentObserver.value = const ApiResult.init();
                                    }
                                  },
                                ),
                              )),
                              const SizedBox(height: 20),
                            ]),
                      ),
                    ),
                  ),
                ],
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
}

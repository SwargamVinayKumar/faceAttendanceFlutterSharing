import 'dart:io';

import 'package:face_attendance_flutter/attendance_supervicer_pages/detected_employees_list_page.dart';
import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:facesdk_plugin/facesdk_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../person.dart';
import '../utils/app_styles.dart';
import '../utils/image_picker_controller.dart';
import '../view_model/attendance_view_model.dart';

class CaptureEmployeesPage extends StatefulWidget {
  final List<Person> employeeList;
  const CaptureEmployeesPage({super.key,required this.employeeList});

  @override
  State<CaptureEmployeesPage> createState() => _CaptureEmployeesPageState();
}

class _CaptureEmployeesPageState extends State<CaptureEmployeesPage> {
  final authViewModel = Get.put(AuthViewModel());
  final attendanceViewModel = Get.put(AttendanceViewModel());
  final _facesdkPlugin = FacesdkPlugin();
  RxBool loading = false.obs;
  double _livenessThreshold = 0;
  double _identifyThreshold = 0;
  final hlImageController = Get.put(ImagePickerControllerComponent());



  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    String? livenessThreshold = prefs.getString("liveness_threshold");
    String? identifyThreshold = prefs.getString("identify_threshold");
    setState(() {
      _livenessThreshold = double.parse(livenessThreshold ?? "0.85");
      _identifyThreshold = double.parse(identifyThreshold ?? "0.8");
    });
  }

  Future<List<Person>?> detectEmployees() async{
    try{
      if(hlImageController.cameraFile.value.path.isEmpty){
        Get.snackbar("","Capture Image To Detect Employees",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return null;
      }
      var rotatedImage = await FlutterExifRotation.rotateImage(path: hlImageController.cameraFile.value.path);
      final faces = await _facesdkPlugin.extractFaces(rotatedImage.path);
      List<Person> recognizedFaces = [];
      if(faces.length >0){
        for(final face in faces){
          double maxSimilarity = -1;
          double maxLiveness = -1;
          String maxSimilarityName = "";
          String maxSimilarityId = "";
          var enrolledFace,identifiedPersonTemplates,identifiedFace;

          for (var person in widget.employeeList) {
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
            recognizedFaces.add(Person(name: maxSimilarityName, personnelId: maxSimilarityId, faceJpg:enrolledFace, templates: identifiedPersonTemplates));
          } else if (maxSimilarity < _identifyThreshold && maxLiveness > _livenessThreshold) {

          }
        }
        print(recognizedFaces.length);
        return recognizedFaces;
      }
      else {
        Get.snackbar("","No Faces Detected",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return null;
      }
    }
    catch(err){
      Get.snackbar("", err.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onInit: () async {
        await loadSettings();
        await hlImageController.captureSelfie();
      },
      child: Scaffold(
        backgroundColor: CustomColors.white,
        body: SafeArea(
          top: true,
          child: Stack(
            children: [
              Column(
                children: [
                  const Heading(buttonTxt: "Camera"),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Center(
                      child: Obx(() => hlImageController.cameraFile.value.path.isNotEmpty
                          ? Image.file(File(hlImageController.cameraFile.value.path),fit: BoxFit.cover)
                          : Text(
                        "Re-Take and Capture Image",
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: CustomColors.primary),
                      )),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            await hlImageController.captureSelfie();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CustomColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            minimumSize: const Size(120, 45),
                          ),
                          child: const Text(
                            "Re-Take",
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            loading.value = true;
                            final detectedEmployeesList = await detectEmployees();
                            hlImageController.cameraFile.value = File('');
                            loading.value = false;
                            if(detectedEmployeesList?.isEmpty == true && detectedEmployeesList != null){
                              Get.snackbar("","No Employees Found Please Try Again",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                            }
                            else if(detectedEmployeesList?.isNotEmpty == true){
                              attendanceViewModel.detectedEmployeesList.value = detectedEmployeesList!;
                              Get.to(() => const DetectedEmployeesListPage());
                            }
                            // Confirm button action
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CustomColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            minimumSize: const Size(120, 45),
                          ),
                          child: const Text(
                            "Confirm",
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Obx(() => loading.value ? Container(width: double.infinity,height: double.infinity,color: CustomColors.gray.withOpacity(0.5),child: Center(child: IntrinsicHeight(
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
              ))) : SizedBox())
            ],
          ),
        ),
      ),
    );
  }
}

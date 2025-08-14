import 'dart:convert';
import 'dart:typed_data';

import 'package:face_attendance_flutter/components/profile_menu.dart';
import 'package:face_attendance_flutter/pages/change_password_page.dart';
import 'package:face_attendance_flutter/pages/login_page.dart';
import 'package:face_attendance_flutter/pages/splash_screen.dart';
import 'package:face_attendance_flutter/utils/auth_utils.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../api/api_provides.dart';
import '../components/label_value_txt.dart';
import '../response_model/auth_response_model.dart';
import '../utils/firebase_notification.dart';
import '../utils/preference_manager.dart';

class ProfilePageTab extends StatefulWidget {
  const ProfilePageTab({super.key});

  @override
  State<ProfilePageTab> createState() => _ProfilePageTabState();
}

class _ProfilePageTabState extends State<ProfilePageTab> {
  final preferenceManager = Get.put(PreferenceManager());
  final hivePreferenceManager = Get.put(HivePreferenceManager());
  final authViewModel = Get.put(AuthViewModel());
  RxString version = "".obs;
  RxBool loading = false.obs;


  void logOutConfirmationDialog(){
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text("Are You Sure You Want To Log Out?",style:TextStyle(fontSize: 16,color: CustomColors.textColor,fontWeight: FontWeight.w700)),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Get.back();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CustomColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          minimumSize: const Size(70, 40),
                        ),
                        child: const Text(
                          "No",
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          loading.value = true;
                            try{
                              Get.back();
                              if(authViewModel.internetConnection.value == true){
                                final id = await preferenceManager.getValue('employeeId');
                                final entity = await preferenceManager.getValue('entity');
                                await FireBaseNotification().unsubscribeFromTopic(entity);
                                await FireBaseNotification().unsubscribeFromTopic(id ?? "");
                              }
                              await authViewModel.deleteAllData('person');
                              await authViewModel.deleteAllData('employee');
                              await preferenceManager.clearAll();
                              await hivePreferenceManager.clearAll();
                              loading.value = false;
                              Get.snackbar("","Logged out successfully!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                              Get.offAll(() => const LoginPage());
                            }
                            catch(e){
                              loading.value = false;
                              print(e.toString());
                              Get.snackbar("",e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                            }
                          },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: CustomColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          minimumSize: const Size(70, 40),
                        ),
                        child: const Text(
                          "Yes",
                          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: CustomColors.white,body: StatefulWrapper(
      onInit: () async {
        version.value = await AuthUtils.getAppVersion() ?? "";
      },
      onStart: () async {
        final internetConnection = await AuthUtils.hasInternetConnection();
        authViewModel.internetConnection.value = internetConnection;
      },
      child: SafeArea(top: true,child:
      SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 30),
            GestureDetector(
              onTap: (){
                FirebaseCrashlytics.instance.crash();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Text("Profile",style: TextStyle(fontSize: 22,color: CustomColors.black,fontWeight: FontWeight.w700)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Obx(() => authViewModel.loginObserver.value.maybeWhen(
                  success: (response){
                    final data = (response as LoginResponseModel);
                    final profilePic = AuthUtils.decodeBase64Image(data.employeePhoto??"");
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        profilePic != null ? Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: SizedBox(width: 80,height:80,child: ClipRRect(borderRadius:
                        BorderRadius.circular(200),child: Image.memory(profilePic!,fit: BoxFit.cover,))),
                      ) : SizedBox(),
                      SizedBox(height: 10),
                      LabelValueTxt(label: "Employee Name", value: data.employeeName),
                      LabelValueTxt(label: "Personnel Id", value: data.employeeId),
                      LabelValueTxt(label: "Designation", value: data.employeeDesignation),
                      LabelValueTxt(label: "Department", value: data.employeeDepartment),
                      LabelValueTxt(label: "Personnel Area", value: data.personnelArea),
                      LabelValueTxt(label: "Personnel Sub Area", value: data.personnelSubArea),
                    ],);
                  },
                  orElse: () => const Column(children: [
                    LabelValueTxt(label: "Employee Name", value: ""),
                    LabelValueTxt(label: "Personnel Id", value: ""),
                    LabelValueTxt(label: "Designation", value: ""),
                    LabelValueTxt(label: "Department", value: ""),
                    LabelValueTxt(label: "Personnel Area", value: ""),
                    LabelValueTxt(label: "Personnel Sub Area", value:"")
                  ],))
              ),
            ),
            const Divider(),
            ProfileMenu(title: "Change Password", image: "assets/images/settings.png", onTapped: (){
              authViewModel.loginObserver.value.maybeWhen(
                  success: (data) async {
                    final responseData = (data as LoginResponseModel);
                    Get.to(() => ChangePasswordPage(heading:true,employeeId: responseData.employeeId,password: "pvvnl@123"));
                  },
                  orElse: (){});
            }),
            const Divider(),
            Obx(() =>
            loading.value == true ? SizedBox(
              width: double.infinity,
              child: Center(child: SizedBox(width: 30,height: 30,child: CircularProgressIndicator(color: CustomColors.primary),)),
            ) :  ProfileMenu(title: "Log Out", image: "assets/images/log_out.png", onTapped: (){
                logOutConfirmationDialog();
              }),
            ),
            const SizedBox(height: 40),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Obx(() => Text(version.value,style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w600))),
              ),
            ),
            const SizedBox(height: 40),
          ],),
      )),
    ),);
  }


}

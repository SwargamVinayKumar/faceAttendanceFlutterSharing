import 'package:face_attendance_flutter/components/custom_logo.dart';
import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/request_model/auth_request_model.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../components/custom_edit_txt.dart';
import '../components/custom_progress_bar.dart';
import '../components/primary_button.dart';
import '../utils/custom_colors.dart';

class ChangePasswordPage extends StatelessWidget {
  final bool? heading;
  final String? employeeId;
  final String? password;
  const ChangePasswordPage({super.key,this.heading, this.employeeId, this.password});

  @override
  Widget build(BuildContext context) {
    final authViewModel = Get.put(AuthViewModel());
    final TextEditingController passwordController = TextEditingController();
    final TextEditingController confirmPasswordController = TextEditingController();
    return Scaffold(
      backgroundColor: CustomColors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            heading ==  true ? Heading(buttonTxt: "Change password") :
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Text("Change Password",style: TextStyle(fontSize: 20,color: CustomColors.black,fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    const SizedBox(height: 40),
                  CustomEditTxt(controller: passwordController, label: "Enter New Password", hint: "Enter Your New Password",isPassword:true),
                  CustomEditTxt(controller: confirmPasswordController, label: "Confirm Password", hint: "Enter Your Confirm Password",isPassword:true),
                  const SizedBox(height: 40),
                  Obx(() => authViewModel.changePasswordObserver.value.maybeWhen(
                      loading: () => const CustomProgressBar(),
                      orElse: () => PrimaryButton(buttonTxt: "Confirm", buttonClick: () {
                        if(passwordController.text.trim().toLowerCase().toString() != confirmPasswordController.text.trim().toLowerCase().toString()){
                          Get.snackbar("","Password Not Match Re Enter Password Correctly",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                            return;
                        }
                        // else if(passwordController.text.trim().toLowerCase().toString() == (password ?? "").toLowerCase()){
                        //   Get.snackbar("Error","This Password Is Already Used",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                        //   return;
                        // }
                        final request = ChangePasswordRequestModel(employeeId: employeeId ?? "", newPassword:passwordController.text.toString(), oldPassword: password ?? "");
                        print("password");
                        print(request);
                        authViewModel.performChangePassword(request);
                      },))
                  ),
                ],
              ),
            ),
            const Expanded(child: SizedBox()),
            const Center(child: CustomLogo(height: 50, width: 180,))
          ],
        )),);
  }
}

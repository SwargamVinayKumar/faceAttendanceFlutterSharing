import 'package:face_attendance_flutter/components/custom_edit_txt.dart';
import 'package:face_attendance_flutter/components/custom_logo.dart';
import 'package:face_attendance_flutter/components/primary_button.dart';
import 'package:face_attendance_flutter/request_model/auth_request_model.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../api/api_result.dart';
import '../components/custom_progress_bar.dart';
import '../utils/auth_utils.dart';
import '../utils/custom_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController personalIdController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final authViewModel = Get.put(AuthViewModel());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.white,
      body:
    SafeArea(top: true,child: Padding(
      padding: const EdgeInsets.all(15),
      child: SingleChildScrollView(
        child: Column(children: [
          const SizedBox(height: 30),
          const CustomLogo(height:80,width: double.infinity),
          const SizedBox(height: 50),
          CustomEditTxt(controller: personalIdController, label: "Personnel ID", hint: "Enter Your Personnel Id"),
          CustomEditTxt(controller: passwordController, label: "Password", hint: "Enter Your Personnel Password",isPassword: true),
          const SizedBox(height: 30),
          Obx(() => authViewModel.loginObserver.value.maybeWhen(
              loading: () => const CustomProgressBar(),
              orElse: () => PrimaryButton(buttonTxt: "Login", buttonClick: () async {
                if (personalIdController.text.trim().isEmpty || passwordController.text.trim().isEmpty) {
                  Get.snackbar(
                    "",
                    personalIdController.text.trim().isEmpty ? "Personal Id can not be blank" : "Password can not be blank",
                    backgroundColor: CustomColors.primary,
                    colorText: CustomColors.white,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                  return;
                }
                authViewModel.loginObserver.value = const ApiResult.loading();
                final version = await AuthUtils.getAppVersion();
                final deviceData = await AuthUtils.getDeviceDetails();
                final request = LoginRequestModel(mobileNumber: passwordController.text.toString(), mobileDevice: deviceData["deviceId"] ?? "", mobileVersion: deviceData['deviceVersion'] ?? "", mobileAppVersion: version ?? "", employeeId: personalIdController.text.toString(), imei: deviceData['imei'] ?? "");
                await authViewModel.performLogin(request,false);
              }))
          )
        ],),
      ),
    )),);
  }
}

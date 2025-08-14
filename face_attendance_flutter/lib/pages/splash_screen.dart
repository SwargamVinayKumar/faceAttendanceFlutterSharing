import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:face_attendance_flutter/api/api_provides.dart';
import 'package:face_attendance_flutter/api/api_result.dart';
import 'package:face_attendance_flutter/api/attendance_api_provider.dart';
import 'package:face_attendance_flutter/pages/enroll_screen_page.dart';
import 'package:face_attendance_flutter/pages/login_page.dart';
import 'package:face_attendance_flutter/pages/employee_main_page.dart';
import 'package:face_attendance_flutter/pages/supervisor_main_page.dart';
import 'package:face_attendance_flutter/pages/update_version_screen.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:face_attendance_flutter/utils/firebase_notification.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:facesdk_plugin/facesdk_plugin.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/primary_button.dart';
import '../response_model/auth_response_model.dart';
import '../settings.dart';
import '../utils/auth_utils.dart';
import '../utils/preference_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final authViewModel = Get.put(AuthViewModel());
  final preferenceManager = Get.put(PreferenceManager());
  final hivePreferenceManager = Get.put(HivePreferenceManager());

  final apiProvider = Get.find<ApiProvider>();
  final attendanceApiProvider = Get.find<AttendanceApiProvider>();

  String _warningState = "";
  bool _visibleWarning = false;
  final _facesdkPlugin = FacesdkPlugin();
  bool usbDebuggingEnabled = false;
  String? selectedValue = 'Choose An Entity';
  List<String> items = ['Choose An Entity', 'PVVNL', 'DVVNL'];


  void usbDebuggingDialog(bool developerOption){
    showDialog(
      context: context,
      barrierDismissible: false,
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
                Text("Security Check",style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                const SizedBox(height: 10),
                Text(developerOption ? "Please Disable Developer Options" :"Please Disable Usb Debugging",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                const SizedBox(height: 20),
                PrimaryButton(buttonTxt: "Exit", buttonClick: () async {
                  if (Platform.isAndroid) {
                    SystemNavigator.pop();
                  } else if (Platform.isIOS) {
                    exit(0);
                  }
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  void autoDateAndTimeDialog(){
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
                Text("Security Check",style: TextStyle(fontSize: 18,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                const SizedBox(height: 10),
                Text("Please Enable Auto Date And Time To Mark Attendance",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                const SizedBox(height: 20),
                PrimaryButton(buttonTxt: "Exit", buttonClick: (){
                  if (Platform.isAndroid) {
                    SystemNavigator.pop();
                  } else if (Platform.isIOS) {
                    exit(0);
                  }
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> init() async {
    final invalidVersion = await authViewModel.validateVersion();
    if(invalidVersion == true){
      Get.offAll(() => const UpdateVersionScreen());
      return;
    }
    final entity = await preferenceManager.getValue("entity") ?? "Choose An Entity";
    setState(() {
      selectedValue = entity == "PVVNL" ? "PVVNL" : entity == "DVVNL" ? "DVVNL" : "Choose An Entity";
    });
    authViewModel.entity.value = entity;
    // await checkUsbDebugging();
    // if(usbDebuggingEnabled){
    //   usbDebuggingDialog();
    //   return;
    // };
    int facepluginState = -1;
    String warningState = "";
    bool visibleWarning = false;

    try {
      if (Platform.isAndroid) {
        await _facesdkPlugin.setActivation(
            "acbdF/vPTQnXc8luPFwfnypqIV4jOoOBqZ/GtuRaQ1Y5Nl75LwQySCKH26v4f5qDZqueiNLXdTjJv2sIlQ6cXvnPzoMuB3tsYQYcUL1Cw3mdLkCV5skuHHfTpeLzW03P8SOC9OjQougTz0/dVmh5Tz6LQxun28Yq6VKTIZ7xk7OSZPbTqjiGiH/wLAtPQuyKXhAlfwWqbJ3xlnYVBTHbvYUe7HSA/gCc71lKc6qWpNPHYVhVZskNgmo7IZWF3VEURLALRUV1+sJ+1do6vaNtK3F1ON/CBgWquCabO1JPz34JW5dwOCSAnLy1wWUOvoRnpbH6+QZp3rbgVZRKBwTurw==")
            .then((value) {
          facepluginState = value ?? -1;
        });
      }else if (Platform.isIOS) {
        await _facesdkPlugin
            .setActivation(
            "ctUUioQD/RVGBw0u+b7Oj0veGY6dCyxj4cUbACuZqWQLifDDbIE+gdTqU1ZdMgUpFcKtFhGapV+oxRrbO93V7FD1peSVv2m8Jwa3kqk2C/QqNHDAyvwFN+RH9UrbvJ8w1ox+wvd3OTVl1qdkJYHvU1uuT71KKt6fmAgpHF+OXyoDDof6kPCYwB1RfzzaCNrglMcYWjIEahfOv2BrvfnGKPecupYo/KO7Rc4pivIpmeFyAeVTkcbHIF/CTkdLD3xAR6ilkb7sxICsKluZpSlzfh6JT5P5gPc5Q4sWiL8wA1GLKlZ/ /w+hZWTy237CQz0yP3/njBfNIM+/nrPzbyuAhA==").then((value) {facepluginState = value ?? -1;
          });
      }else {
        await _facesdkPlugin.setActivation("nWsdDhTp12Ay5yAm4cHGqx2rfEv0U+Wyq/tDPopH2yz6RqyKmRU+eovPeDcAp3T3IJJYm2LbPSEz"
            "+e+YlQ4hz+1n8BNlh2gHo+UTVll40OEWkZ0VyxkhszsKN+3UIdNXGaQ6QL0lQunTwfamWuDNx7Ss"
            "efK/3IojqJAF0Bv7spdll3sfhE1IO/m7OyDcrbl5hkT9pFhFA/iCGARcCuCLk4A6r3mLkK57be4r"
            "T52DKtyutnu0PDTzPeaOVZRJdF0eifYXNvhE41CLGiAWwfjqOQOHfKdunXMDqF17s+LFLWwkeNAD"
            "PKMT+F/kRCjnTcC8WPX3bgNzyUBGsFw9fcneKA==")
            .then((value) {
          facepluginState = value ?? -1;
        });
      }

      if (facepluginState == 0) {
        await _facesdkPlugin.init().then((value) => facepluginState = value ?? -1);
      }
    } catch (e) {}

    await SettingsPageState.initSettings();

    final prefs = await SharedPreferences.getInstance();
    int? livenessLevel = prefs.getInt("liveness_level");

    try {
      await _facesdkPlugin.setParam({'check_liveness_level': livenessLevel ?? 0});
    } catch (e) {}

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    print(facepluginState);
    print("STATUS");
    if (!mounted) return;

    if (facepluginState == -1) {
      warningState = "Invalid license!";
      visibleWarning = true;
    } else if (facepluginState == -2) {
      warningState = "License expired!";
      visibleWarning = true;
    } else if (facepluginState == -3) {
      warningState = "Invalid license!";
      visibleWarning = true;
    } else if (facepluginState == -4) {
      warningState = "No activated!";
      visibleWarning = true;
    } else if (facepluginState == -5) {
      warningState = "Init error!";
      visibleWarning = true;
    }

    setState(() {
      _warningState = warningState;
      _visibleWarning = visibleWarning;
    });

    if(_visibleWarning == true) return;
    final internet = await AuthUtils.hasInternetConnection();
    authViewModel.internetConnection.value = internet;
    await FireBaseNotification().requestNotificationPermission();
    if(authViewModel.internetConnection.value == true){
      await FireBaseNotification().subscribeToTopic(entity);
    }


    if(entity != "Choose An Entity"){
      navigate();
    }

  }

  void navigate(){
    Future.delayed(const Duration(seconds: 1), () async {
      final jsonString = await hivePreferenceManager.getValue("userDetails");
      bool devOptions = await authViewModel.isDeveloperOptionsEnabled();
      bool usbDebugging = await authViewModel.isUsbDebuggingEnabled();
      bool autoTimeEnable = await authViewModel.isAutoTimeEnabled();
      if(devOptions == true || usbDebugging  == true){
        usbDebuggingDialog(devOptions);
      }
      else if(autoTimeEnable == false){
        autoDateAndTimeDialog();
      }
      else{
        if(jsonString != null){
          final responseData = LoginResponseModel.fromJson(jsonDecode(jsonString));
          authViewModel.loginObserver.value = ApiResult.success(responseData);
          if(authViewModel.internetConnection.value == true){
            await FireBaseNotification().subscribeToTopic(responseData.employeeId ?? "");
          }
          await authViewModel.pageNavigation(responseData);
          // Get.offAll(() => EnrollScreenPage(employId: responseData.employeeId ?? "", employName: responseData.employeeName ?? ""));
        }
        else{
          Get.offAll(() => const LoginPage());
        }
      }
    });
  }

  // Future<void> _checkAndRequestPermissions() async {
  //   PermissionStatus status = await Permission.notification.status;
  //   if (!status.isGranted) {
  //     PermissionStatus newStatus = await Permission.notification.request();
  //     if (newStatus.isGranted) {
  //     } else {
  //       Get.snackbar("","Notification Permission Denied",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
  //     }
  //   }
  //   else{
  //     Get.snackbar("","Notification Permission Denied",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
  //   }
  // }



  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onInit: () async {
        await init();
        // _checkAndRequestPermissions();
      },
      child: Scaffold(
        backgroundColor: CustomColors.white,
        body: SafeArea(
          top:true,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment:CrossAxisAlignment.center,
              children: [
                selectedValue == "Choose An Entity" ? Column(
                  children: [
                    SizedBox(width: 100,height:100,child: Image.asset('assets/images/entity.jpg')),
                    Text("",style: TextStyle(fontSize: 25,color: CustomColors.black,fontWeight: FontWeight.w700)),
                    Text("Facial Attendance",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w600))
                  ],
                ) : selectedValue == "PVVNL" ? Column(
                  children: [
                    SizedBox(width: 100,height:100,child: Image.asset('assets/images/app_logo.png')),
                    Text("PVVNL",style: TextStyle(fontSize: 25,color: CustomColors.black,fontWeight: FontWeight.w700)),
                    Text("Facial Attendance",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w600))
                  ],
                ) : Column(
                  children: [
                    SizedBox(width: 100,height:100,child: Image.asset('assets/images/dvvnl_logo.png')),
                    Text("DVVNL",style: TextStyle(fontSize: 25,color: CustomColors.black,fontWeight: FontWeight.w700)),
                    Text("Facial Attendance",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w600))
                  ],
                ),
                SizedBox(height: 20),
                if(selectedValue == "Choose An Entity") DropdownButton<String>(
                  value: selectedValue,
                  onChanged: (String? newValue) async {
                    setState(() {
                      selectedValue = newValue;
                    });
                    if(selectedValue == "PVVNL" || selectedValue == "DVVNL"){
                      authViewModel.entity.value = selectedValue.toString();
                      apiProvider.changeBaseUrl(selectedValue ?? "");
                      attendanceApiProvider.changeBaseUrl(selectedValue ?? "");
                      navigate();
                    }
                  },
                  items: items.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
                Visibility(
                    visible: _visibleWarning,
                    child: Container(
                      width: double.infinity,
                      height: 40,
                      color: Colors.redAccent,
                      child: Center(
                        child: Text(
                          _warningState,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ))
            ],),
          )),),
    );
  }


}

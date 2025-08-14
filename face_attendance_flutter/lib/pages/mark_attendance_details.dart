import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:face_attendance_flutter/attendance_supervicer_pages/capture_employees_page.dart';
import 'package:face_attendance_flutter/components/custom_edit_txt.dart';
import 'package:face_attendance_flutter/components/primary_button.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/components/location_bottom_sheet.dart';
import 'package:face_attendance_flutter/pages/face_attendance_page.dart';
import 'package:face_attendance_flutter/utils/preference_manager.dart';
import 'package:face_attendance_flutter/view_model/attendance_view_model.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../components/label_image_button.dart';
import '../components/label_value_txt.dart';
import '../person.dart';
import '../response_model/auth_response_model.dart';
import '../utils/custom_colors.dart';

class MarkAttendanceDetails extends StatefulWidget {
  final bool isSSo;
  const MarkAttendanceDetails({super.key,required this.isSSo});

  @override
  State<MarkAttendanceDetails> createState() => _MarkAttendanceDetailsState();
}

class _MarkAttendanceDetailsState extends State<MarkAttendanceDetails> {
  String locationText = "Fetching location...";
  final preferenceManager =  Get.put(PreferenceManager());
  final authViewModel = Get.put(AuthViewModel());
  final attendanceViewModel = Get.put(AttendanceViewModel());
  String formattedDate = DateFormat("EEEE dd-MM-yyyy").format(DateTime.now());
  String timerTxt = DateFormat("HH:mm:ss").format(DateTime.now());
  Timer? timer;
  bool isSwitched = true;

  @override
  void initState(){
    super.initState();
    startTimer();

  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      setState(() {
        timerTxt = DateFormat("HH:mm:ss").format(DateTime.now());
      });
    });
  }



  void showBottomSheet() {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      isScrollControlled: true,
      barrierColor: Colors.black.withOpacity(0.5), // Set background overlay
      isDismissible: false, // Prevent closing when tapping outside
      enableDrag: false,
      builder: (BuildContext context) {
        return const LocationBottomSheet();
      },
    );
  }

  /// Fetch user's current location
  Future<void> _getCurrentLocation() async {
    try {
      await Geolocator.requestPermission();
      LocationPermission locationPermission = await Geolocator.checkPermission();
      print("permission");
      print(locationPermission);
      if (locationPermission == LocationPermission.denied){
        Get.snackbar("","Location Permission Denied",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        return;
      };
      try {
        showBottomSheet();
        final position = await Geolocator.getCurrentPosition();
        print(position.latitude);
        print(position.longitude);
        attendanceViewModel.latitude.value = position.latitude;
        attendanceViewModel.longitude.value = position.longitude;
        Get.back();
        // final tableName = widget.selfAttendance ? 'person' : 'employee';
        final personList = await authViewModel.loadAllData('person');
        final employeeList = widget.isSSo ? await authViewModel.loadAllData('employee') : <Person>[];
        final employeesList = [...personList, ...employeeList];
        if (employeesList.isNotEmpty) {
          authViewModel.loginObserver.value.whenOrNull(success: (data) async {
            final userData = (data as LoginResponseModel);
            // final isInRange = isWithinRange(,position.longitude,28.567454,77.322161,100);
            print("Heloo1");
            print(userData.locationList);
            if(userData.locationList == null) {
              Get.snackbar("","No Locations Found",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
               return;
            }
            if(userData.timings == null) {
              Get.snackbar("","No Timings Found",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
              return;
            }
            final now = DateTime.now();
            final timings = userData.timings;

            DateTime? inTime;
            if (userData.timings?.inTime != null) {
              final parts = userData.timings?.inTime?.split(':');
              inTime = DateTime(now.year, now.month, now.day, int.parse(parts![0]), int.parse(parts[1]));
            }

            DateTime? outTime;
            if (timings?.outTime != null) {
              final parts = timings?.outTime!.split(':');
              outTime = DateTime(now.year, now.month, now.day,
                  int.parse(parts![0]), int.parse(parts![1]));
            }

            final allowedInMinutes = int.tryParse(timings?.allowedInMinutes ?? '0') ?? 0;
            final allowedOutMinutes = int.tryParse(timings?.allowedOutMinutes ?? '0') ?? 0;

            print("Hello Value");
            print(now);
            print(inTime);
            // Logic
            if (timings?.timingType == "IN-ONLY") {
              if (inTime != null && now.isAfter(inTime)) {
                print("✅ Passed 1 - Proceed to next page");
              } else {
                Get.snackbar("","❌ You are outside the allowed IN time ${userData.timings?.inTime}",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                return;
              }
            }

            if (timings?.timingType == "FIXED") {
              final inOk = inTime != null && now.isAfter(inTime);

              final outOk = outTime != null && now.isAfter(outTime) && now.isBefore(outTime.add(Duration(minutes: allowedOutMinutes)));

              if (inOk && outOk) {
                print("✅ Passed 2 - Proceed to next page");
              } else {
                Get.snackbar("","❌ You are outside the allowed IN/OUT time",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                return;
              }
            }

            final prefs = await SharedPreferences.getInstance();
            prefs.setInt("camera_lens",userData.cameraMode == "BACK" ? 0 : 1);


            final isInRange = userData.locationList?.any((locationResponse) => isWithinRange(position.latitude,position.longitude,double.tryParse(locationResponse.latitude ?? "0.0") ?? 0.0,double.tryParse(locationResponse.longitude ?? "0.0") ?? 0.0,double.tryParse(locationResponse.radius ?? "50") ?? 100));
            if(isInRange == true){
              Get.to(() => FaceAttendancePage(personList:employeesList, isSso: widget.isSSo));
            }
            else{
              remarkDialog(employeesList);
            }
          });
        }
        else{
          Get.snackbar("","No Face Detected Please Enroll",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
        }
      } catch (e) {
        Get.back();
        throw "Please turn on your GPS";
      }
    } catch (e) {
      Get.snackbar("",e.toString(),backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
      setState(() {
        locationText = "Failed to get location: $e";
      });
    }
  }


  bool isWithinRange(double lat1, double lon1, double lat2, double lon2, double rangeInMeters) {
    print("${lat1} ${lon1} ${lat2} ${lon2}");
    double distance = Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
    final geoStatus = distance <= rangeInMeters;
    attendanceViewModel.geoStatus.value = geoStatus ? "IN" : "OUT";
    return geoStatus;
  }

  void remarkDialog(List<Person> personList){
    final TextEditingController remarkController = TextEditingController();
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                  const SizedBox(),
                  IconButton(onPressed: (){
                    Get.back();
                  }, icon: Icon(Icons.cancel_outlined))
                ],),
                CustomEditTxt(controller: remarkController, label: "Enter Reason For Outside Attendance", hint: "Enter Reason For Outside Attendance"),
                const SizedBox(height: 20),
                PrimaryButton(buttonTxt: "Submit", buttonClick: () async {
                  if(remarkController.text.trim().toString().isEmpty){
                    Get.snackbar("","Reason Should Not Be Empty",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                    return;
                  }
                  attendanceViewModel.remark.value = remarkController.text.toString();
                  Get.back();
                  Get.to(() => FaceAttendancePage(personList:personList, isSso: widget.isSSo));
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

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
                PrimaryButton(buttonTxt: "Ok", buttonClick: () async {
                  Get.back();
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
                PrimaryButton(buttonTxt: "Ok", buttonClick: (){
                   Get.back();
                }),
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
      onInit:() async {
        final prefs = await SharedPreferences.getInstance();
        prefs.setInt("camera_lens",1);
      },
      child: Scaffold(
        backgroundColor: CustomColors.white,
        body: SafeArea(
          top: true,
          child: Column(
            children: [
              Heading(buttonTxt: "Mark Attendance", buttonClick: () {
                Get.back();
              }),
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: CustomColors.primary.withOpacity(0.5),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                width:MediaQuery.sizeOf(context).width * 0.5,
                                child: Column(
                                  children: [
                                    Obx(() =>  authViewModel.loginObserver.value.maybeWhen(
                                        success: (data){
                                          final responseData = (data as LoginResponseModel);
                                          return Text(responseData.employeeName ?? "",style: TextStyle(fontSize: 18,color: CustomColors.black,fontWeight: FontWeight.w700));
                                        },
                                        orElse: () => Text("...",style: TextStyle(fontSize: 18,color: CustomColors.black,fontWeight: FontWeight.w700)))),
                                    const SizedBox(height: 5),
                                    Text("Mark Daily Attendance",
                                        style: TextStyle(
                                            fontSize: 16,
                                            color: CustomColors.black,
                                            fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                              Visibility(
                                visible: false,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text("${isSwitched ? "FRONT" : "BACK"} CAMARA",style: TextStyle(fontSize: 14,color: CustomColors.black,fontWeight: FontWeight.w600)),
                                    Switch(
                                      value: isSwitched,
                                      onChanged: (value) async {
                                        final prefs = await SharedPreferences.getInstance();
                                        prefs.setInt("camera_lens",value == true ? 1 : 0);
                                        setState(() {
                                          isSwitched = value;
                                        });
                                      },
                                      activeColor: CustomColors.primary,
                                      inactiveThumbColor: Colors.grey,
                                    ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 30),
                          // Text(locationText, // Show location data
                          //     style: const TextStyle(fontSize: 14, color: Colors.black)),
                          const SizedBox(height: 50),
                          Center(
                            child: SizedBox(
                              width: 200,
                              child: Text(formattedDate, textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          Center(
                            child: SizedBox(
                              width: 200,
                              child: Text(timerTxt, textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 20, color: Colors.black, fontWeight: FontWeight.w600)),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: SizedBox(
                              height: 200,
                              width: 200,
                              child: LabelImageButton(
                                  onClick: () async {
                                    bool devOptions = await authViewModel.isDeveloperOptionsEnabled();
                                    bool usbDebugging = await authViewModel.isUsbDebuggingEnabled();
                                    bool autoDateAndTimeEnable = await authViewModel.isAutoTimeEnabled();
                                    if(autoDateAndTimeEnable == false){
                                      autoDateAndTimeDialog();
                                    }
                                    else if(devOptions == true || usbDebugging  == true){
                                      usbDebuggingDialog(devOptions);
                                    }else{
                                      await _getCurrentLocation();
                                    }
                                  },
                                  image: "assets/images/mark_attendance.png",
                                  labelTxt: "MARK ATTENDANCE"),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Center(
                            child: Obx(() =>
                            attendanceViewModel.faceDetected.value == true && attendanceViewModel.identifiedPersonalId.toString().trim().isNotEmpty && attendanceViewModel.identifiedName.toString().trim().isNotEmpty && attendanceViewModel.attendanceMarked.toString().trim().isNotEmpty ? Column(
                                children: [
                                  LabelValueTxt(label: "Employee Id", value: attendanceViewModel.identifiedPersonalId),
                                  LabelValueTxt(label: "Employee Name", value: attendanceViewModel.identifiedName),
                                  LabelValueTxt(label: "Attendance Marked Time ", value: attendanceViewModel.attendanceMarked),
                                ],
                              ) : attendanceViewModel.faceDetected.value == false ?  Text("Employee Not Matched ,Please Try Again",style: TextStyle(fontWeight: FontWeight.w600,fontSize: 16,color: CustomColors.textColor),) : SizedBox(),
                            ),
                          ),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

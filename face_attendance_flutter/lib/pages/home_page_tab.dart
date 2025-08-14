import 'dart:io';

import 'package:face_attendance_flutter/components/label_image_button.dart';
import 'package:face_attendance_flutter/pages/mark_attendance_details.dart';
import 'package:face_attendance_flutter/pages/sso_report_page.dart';
import 'package:face_attendance_flutter/pages/track_attendance_page.dart';
import 'package:face_attendance_flutter/response_model/auth_response_model.dart';
import 'package:face_attendance_flutter/utils/app_styles.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/attendance_view_model.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../components/primary_button.dart';
import '../response_model/attendance_response_model.dart';
import 'package:timezone/timezone.dart' as tz;

import '../utils/auth_utils.dart';

class HomePageTab extends StatefulWidget {
  final List<LabelValueModel> buttonOptions;
  const HomePageTab({super.key, required this.buttonOptions});

  @override
  State<HomePageTab> createState() => _HomePageTabState();
}

class _HomePageTabState extends State<HomePageTab> {
  final authViewModel =  Get.put(AuthViewModel());
  final attendanceModel =  Get.put(AttendanceViewModel());
  final hivePreferenceManager = Get.put(HivePreferenceManager());
  String formattedDate = DateFormat("EEEE dd-MM-yyyy").format(DateTime.now());
  String month = DateFormat("MMMM").format(DateTime.now());


  List<LabelValueModel> headingLabels = [const LabelValueModel(label: "Present",value: "0"),const LabelValueModel(label: "Absent",value: "0"),const LabelValueModel(label: "Off",value: "0")];

  //
  // Future<bool> isAutoTimeEnabled() async {
  //   DateTime deviceTime = DateTime.now();
  //   DateTime networkTime = await NTP.now();
  //   return (deviceTime.difference(networkTime).inSeconds).abs() < 5;
  // }


  Future<void> _refresh() async{
    final pendingAttendance = await hivePreferenceManager.getAttendanceList('pendingAttendanceStored');
    print(pendingAttendance.length);
    await authViewModel.fetchUserDetails();
    if(authViewModel.internetConnection.value == true){
      await attendanceModel.fetchAttendance();
      authViewModel.loginObserver.value.maybeWhen(
          success: (response){
            final data = (response as LoginResponseModel);
            if((data.takeAttendance == "yes" || data.employeeType == "Supervisor") && pendingAttendance.isNotEmpty){
              attendanceModel.markAttendance(pendingAttendance[0],false,true,data.employeeType == "Supervisor");
            }
            if(data.locationList == null || data.timings == null){
              authViewModel.fetchEmployStatus(false,true);
            }
          },
          orElse: () => null);
    }
  }

  Future<void> markAttendance() async{
    final pendingAttendance = await hivePreferenceManager.getAttendanceList('pendingAttendanceStored');
    if(authViewModel.internetConnection.value == true){
      await authViewModel.fetchUserDetails();
      authViewModel.loginObserver.value.maybeWhen(
          success: (response){
            final data = (response as LoginResponseModel);
            if((data.takeAttendance == "yes" || data.employeeType == "Supervisor") && pendingAttendance.isNotEmpty){
              attendanceModel.markAttendance(pendingAttendance[0],true,true,data.employeeType == "Supervisor");
            }
            else if(pendingAttendance.isEmpty){
              Get.snackbar("","No Records Found",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
            }
          },
          orElse: () => null);
    }
  }


  void pendingAttendanceDialog(int count){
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
                    }, icon: const Icon(Icons.cancel_outlined))
                  ]),
                const SizedBox(height: 20),
                Text("Pending Attendance To Upload Server",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor),),
                const SizedBox(height: 10),
                Text("${count}",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor),),
                const SizedBox(height: 10),
                PrimaryButton(buttonTxt: "Upload", buttonClick: () async {
                   Get.back();
                   final internet = await AuthUtils.hasInternetConnection();
                   authViewModel.internetConnection.value = internet;
                   if(internet == true){
                     await markAttendance();
                   }
                   else{
                     Get.snackbar("","Check Your Internet Connection",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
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


  @override
  Widget build(BuildContext context) {
    return 
      StatefulWrapper(
        onInit: () async {
          final internetConnection = await AuthUtils.hasInternetConnection();
          authViewModel.internetConnection.value = internetConnection;
          await _refresh();
        },
        onStart: () async {
          final internetConnection = await AuthUtils.hasInternetConnection();
          authViewModel.internetConnection.value = internetConnection;
        },
        onEnd: (){

        },
        child: Scaffold(backgroundColor: CustomColors.primary.withOpacity(0.5),body:
        SafeArea(top:true,child:
            Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(15),
                  child: SingleChildScrollView(
                    child: Column(children: [
                      SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Hello",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w700)),
                              Obx(() =>  authViewModel.loginObserver.value.maybeWhen(
                                success: (data){
                                  final responseData = (data as LoginResponseModel);
                                  return Text(responseData.employeeName ?? "",style: TextStyle(fontSize: 18,color: CustomColors.black,fontWeight: FontWeight.w700));
                                },
                                  orElse: () => Text("..",style: TextStyle(fontSize: 18,color: CustomColors.black,fontWeight: FontWeight.w700))))
                            ],
                          ),
                          ClipRRect(borderRadius: BorderRadius.circular(200),child: Container(
                            height: 40,
                              width: 40,
                              color: CustomColors.white,child: Center(child: Image.asset("assets/images/notification.png",height: 20,width: 20))
                          ))
                        ],
                      ),
                      SizedBox(height: 20),
                      Container(decoration: AppStyles.secondaryContainerStyle,child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("$month Attendance",style: TextStyle(fontSize: 20,color: CustomColors.black,fontWeight: FontWeight.w700)),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              height: 100,
                              child: Obx(() => attendanceModel.attendanceObserver.value.maybeWhen(
                                  success: (response){
                                  final data = (response as AttendanceResponseModel);
                                  final Map<DateTime, String> fetchedAttendance = {
                                    for (var entry in data.data?.table ?? [])
                                      DateTime.parse(entry.date): entry.status
                                  }.map((key, value) => MapEntry(DateTime(key.year, key.month, key.day), value));

                                  final int presentCount = fetchedAttendance.values.where((status) => status == "P").length;
                                  final int absentCount = fetchedAttendance.values.where((status) => status == "A").length;
                                  final int weakOffCount = fetchedAttendance.values.where((status) => status == "W").length;

                                  headingLabels = [LabelValueModel(label: "Present",value: "${presentCount}"),LabelValueModel(label: "Absent",value: "${absentCount}"),LabelValueModel(label: "Off",value: "${weakOffCount}")];
                                  return Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: headingLabels.map((data) => Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(2),
                                        child: Container(decoration: AppStyles.categoryBg1,child:
                                        Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Text(data.label ?? "",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w700)),
                                              Text(data.value ?? '',style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w700))
                                            ],
                                          ),
                                        ),),
                                      ),
                                    )).toList(),
                                  );
                                },
                                  orElse: () => Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: headingLabels.map((data) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(2),
                                    child: Container(decoration: AppStyles.categoryBg1,child:
                                    Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(data.label ?? "",style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w700)),
                                          Text(data.value ?? '',style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w700))
                                        ],
                                      ),
                                    ),),
                                  ),
                                )).toList(),
                              )),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Divider(height:5),
                            const SizedBox(height: 10),
                            Center(child: Text(formattedDate,textAlign: TextAlign.center,style: TextStyle(fontSize: 16,color: CustomColors.black,fontWeight: FontWeight.w700))),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ),),
                      const SizedBox(height: 20),
                      StaggeredGridView.countBuilder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        itemCount:widget.buttonOptions.length,
                        itemBuilder:(BuildContext context, int index) {
                          final option = widget.buttonOptions[index];
                          return LabelImageButton(onClick: () async {
                            if(index == 0){
                              final internetConnection = await AuthUtils.hasInternetConnection();
                              authViewModel.internetConnection.value = internetConnection;
                              await authViewModel.fetchUserDetails();
                              authViewModel.loginObserver.value.maybeWhen(
                                  success: (response) async {
                                    final data = (response as LoginResponseModel);
                                    if(internetConnection == true){
                                      authViewModel.fetchEmployStatus(true,data.employeeType == "Supervisor" ? true : false);
                                    }
                                    else{
                                      if(data.employeeType == "Supervisor"){
                                        Get.to(() => const MarkAttendanceDetails(isSSo: true));
                                      }
                                      else if(data.employeeType == "Employee"){
                                        if(data.takeAttendance == "yes"){
                                          Get.to(() => const MarkAttendanceDetails(isSSo: false));
                                        }
                                        else{
                                          Get.snackbar("","Please Contact Administration officer to verify",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
                                        }
                                      }
                                    }
                                  },
                                  orElse: () => null);
                            }
                            else if(index == 1){
                              Get.to(() => TrackAttendancePage());
                            }
                            else if(index == 2) {
                              final pendingAttendance = await hivePreferenceManager.getAttendanceList('pendingAttendanceStored');
                              pendingAttendanceDialog(pendingAttendance.length);
                            }
                            else if(index == 3) {
                              Get.to(() => const SsoReportPage());
                            }
                          }, image: option.value ?? "", labelTxt: option.label ?? "");
                        },
                        mainAxisSpacing: 4.0,
                        crossAxisSpacing: 4.0,
                        staggeredTileBuilder: (int index) => const StaggeredTile.fit(1),
                      ),
                    ],
                    ),
                  ),
                ),
                Obx(() => authViewModel.employStatusObserver.value.maybeWhen(
                    loading: () =>  Container(width: double.infinity,height: double.infinity,color: CustomColors.gray.withOpacity(0.5),child: Center(child: SizedBox(width: 50,height: 50,child: CircularProgressIndicator(color: CustomColors.primary,)))),
                    orElse: () => const SizedBox()))
              ],
            )),
        ),
      );
  }


}

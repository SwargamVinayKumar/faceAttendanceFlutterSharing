import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/request_model/attedance_request_model.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:face_attendance_flutter/utils/hive_preference_manager.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../components/label_value_txt.dart';
import 'package:get/get.dart';

import '../response_model/auth_response_model.dart';


class SsoReportPage extends StatefulWidget {
  const SsoReportPage({super.key});

  @override
  State<SsoReportPage> createState() => _SsoReportPageState();
}

class _SsoReportPageState extends State<SsoReportPage> {
  final hivePreferenceManager = Get.put(HivePreferenceManager());
  final authViewModel = Get.put(AuthViewModel());
  RxList<MarkAttendanceRequestModel> savedList = <MarkAttendanceRequestModel>[].obs;
  RxList<MarkAttendanceRequestModel> pendingList = <MarkAttendanceRequestModel>[].obs;

  Map<String, Set<String>> mergeAttendanceData(List<MarkAttendanceRequestModel> attendanceList) {
    Map<String, Set<String>> attendanceMap = {};
    for (var record in attendanceList) {
      attendanceMap.putIfAbsent(record.empid, () => <String>{}).add(record.attendanceDate);
    }
    return attendanceMap;
  }

  bool isSameDate(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.white, body:
    StatefulWrapper(
      onInit: () async{
        var savedListResponse = await hivePreferenceManager.getAttendanceList('ssoReportedData');
        if(savedListResponse.isNotEmpty){
          final firstData = savedListResponse[0].attendanceDate;
          final currentData = DateTime.now();
          DateTime date1 = DateFormat("dd-MM-yyyy HH:mm:ss").parse(firstData);
          DateTime date2 = currentData;

          if (!isSameDate(date1, date2)) {
            await hivePreferenceManager.deleteReport();
            savedListResponse = [];
          } else {
            print("Dates are the same. No action needed.");
          }
        }
        final pendingListResponse = await hivePreferenceManager.getAttendanceList('pendingAttendanceStored');
        savedList.value = savedListResponse;
        pendingList.value = pendingListResponse;
      },
      child: SafeArea(
          top:true,
          child:Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Heading(buttonTxt: "Attendance Report"),
              Expanded(child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
                  child: Obx(() => authViewModel.loginObserver.value.maybeWhen(
                      loading: () => Center(child: SizedBox(width: 50,height: 50,child: CircularProgressIndicator(color: CustomColors.primary,))),
                      success: (data){
                        final responseData = (data as LoginResponseModel);
                        return Column(
                          children: [
                            const SizedBox(height: 20),
                            LabelValueTxt(label: "Total Records", value: (responseData.employeeList?.length ?? 0).toString()),
                            const SizedBox(height: 20),
                            LabelValueTxt(label: "Marked Success Count", value: mergeAttendanceData(savedList).length.toString()),
                            // LabelValueTxt(label: "Marked Absent Count", value: ((responseData.employeeList?.length ?? 0) - mergeAttendanceData(savedList).length).toString()),
                            // const SizedBox(height: 20),
                            Divider(),
                            Row(
                              children: [
                              SizedBox(width: 120,child: Text("Employee Id",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700,color: CustomColors.textColor),)),
                              const SizedBox(width: 50),
                              Text("Time",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700,color: CustomColors.textColor),),
                            ],),
                            Divider(),
                            ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: responseData.employeeList?.length ?? 0,
                              itemBuilder: (context, index) {
                                final employeeDataModel = responseData.employeeList?[index];
                                List<String> attendanceDates = savedList.where((e) => e.empid == employeeDataModel?.id).map((e) => e.attendanceDate).toList() ;
                                return Column(
                                  children: [
                                    Row(children: [
                                      SizedBox(width: 120,child: Text(employeeDataModel?.id ?? "",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700,color: CustomColors.textColor),)),
                                      VerticalDivider(
                                        thickness: 2, // Divider thickness
                                        width: 20, // Space taken by the divider
                                        color: Colors.grey, // Divider color
                                      ),
                                      Column(
                                        children:attendanceDates.map((timeStamp) => SizedBox(width: 150,child: Text(timeStamp,style: TextStyle(fontSize: 14,fontWeight: FontWeight.w500,color: CustomColors.textColor),))).toList(),
                                      )
                                    ],),
                                    Divider(),
                                  ],
                                );
                              },
                            ),
                          ],
                        );
                      },
                      orElse: () => const SizedBox())
                  ),
                ),
              ))
            ],
          )),
    ));
  }
}

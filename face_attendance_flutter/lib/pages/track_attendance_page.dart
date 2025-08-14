import 'package:face_attendance_flutter/components/heading.dart';
import 'package:face_attendance_flutter/response_model/attendance_response_model.dart';
import 'package:face_attendance_flutter/utils/custom_colors.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/attendance_view_model.dart';
import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:get/get.dart';

class TrackAttendancePage extends StatefulWidget {
  @override
  _TrackAttendancePageState createState() => _TrackAttendancePageState();
}

class _TrackAttendancePageState extends State<TrackAttendancePage> {
  DateTime _selectedDay = DateTime.now();
  DateTime _focusedDay = DateTime.now();
  final attendanceViewMode = Get.put(AttendanceViewModel());

  // Sample attendance data (true = Present, false = Absent)
  Map<DateTime, String> attendance = {
  }.map((key, value) => MapEntry(DateTime(key.year, key.month, key.day), value));

  void _onDateSelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });
    String formattedDate = DateFormat("dd-MM-yyyy").format(selectedDay);
     attendanceViewMode.fetchDateLogins(formattedDate);
  }

  @override
  Widget build(BuildContext context) {
    return StatefulWrapper(
      onInit: (){
        attendanceViewMode.fetchAttendance();
      },
      child: Scaffold(
        backgroundColor: CustomColors.primary.withOpacity(0.5),
        body: SafeArea(
          top: true,
          child: Container(
            color: CustomColors.white,
            child: Column(
              children: [
                Heading(buttonTxt: "Track Attendance",buttonClick: (){Get.close(1);},),
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() => attendanceViewMode.attendanceObserver.value.maybeWhen(
                               success: (response){
                                 final data = (response as AttendanceResponseModel);
                                 final Map<DateTime, String> fetchedAttendance = {
                                   for (var entry in data.data?.table ?? [])
                                     DateTime.parse(entry.date): entry.status
                                 }.map((key, value) => MapEntry(DateTime(key.year, key.month, key.day), value));

                                 return TableCalendar(
                                   firstDay: DateTime(2020, 1, 1),
                                   lastDay: DateTime(2030, 12, 31),
                                   focusedDay: _focusedDay,
                                   selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                                   onDaySelected: _onDateSelected,
                                   calendarFormat: CalendarFormat.month,
                                   calendarStyle: CalendarStyle(
                                     todayDecoration: BoxDecoration(
                                       color: CustomColors.primary,
                                       shape: BoxShape.circle,
                                     ),
                                     selectedDecoration: BoxDecoration(
                                       color: CustomColors.secondary, // Selected date color
                                       shape: BoxShape.circle,
                                     ),
                                     markerDecoration: BoxDecoration(
                                       color: Colors.transparent, // Default marker color
                                     ),
                                   ),
                                   calendarBuilders: CalendarBuilders(
                                     defaultBuilder: (context, day, focusedDay) {
                                       DateTime normalizedDay = DateTime(day.year, day.month, day.day);
                                       String? attendanceValue = fetchedAttendance[normalizedDay];
                                       if (attendanceValue != null && attendanceValue.isNotEmpty) {
                                         return Container(
                                           margin: EdgeInsets.all(5),
                                           decoration: BoxDecoration(
                                             color: attendanceValue == "P" ? CustomColors.present : attendanceValue == "A" ? CustomColors.absent : attendanceValue == "L" ? CustomColors.leave : attendanceValue == "W" ? CustomColors.weakOff : attendanceValue == "H" ? CustomColors.holiday : attendanceValue == "HD" ? CustomColors.halfDay :  CustomColors.onDuty , // Present = Green, Absent = Red
                                             shape: BoxShape.circle,
                                           ),
                                           child: Center(
                                             child: Text(
                                               day.day.toString(),
                                               style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                             ),
                                           ),
                                         );
                                       }
                                       return null;
                                     },
                                   ),
                                 );
                               },
                              orElse: () => TableCalendar(
                                firstDay: DateTime(2020, 1, 1),
                                lastDay: DateTime(2030, 12, 31),
                                focusedDay: _focusedDay,
                                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                                onDaySelected: _onDateSelected,
                                calendarFormat: CalendarFormat.month,
                                calendarStyle: CalendarStyle(
                                  todayDecoration: BoxDecoration(
                                    color: CustomColors.green,
                                    shape: BoxShape.circle,
                                  ),
                                  selectedDecoration: BoxDecoration(
                                    color: CustomColors.secondary, // Selected date color
                                    shape: BoxShape.circle,
                                  ),
                                  markerDecoration: BoxDecoration(
                                    color: Colors.transparent, // Default marker color
                                  ),
                                ),
                                // Customize individual day cells
                                calendarBuilders: CalendarBuilders(
                                  defaultBuilder: (context, day, focusedDay) {
                                    DateTime normalizedDay = DateTime(day.year, day.month, day.day);
                                    String? attendanceValue = attendance[normalizedDay];
                                    if (attendanceValue != null && attendanceValue.isNotEmpty) {
                                      return Container(
                                        margin: EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: attendanceValue == "P" ? CustomColors.present : attendanceValue == "A" ? CustomColors.absent : attendanceValue == "L" ? CustomColors.leave : attendanceValue == "W" ? CustomColors.weakOff : attendanceValue == "H" ? CustomColors.holiday : attendanceValue == "HD" ? CustomColors.halfDay :  CustomColors.onDuty , // Present = Green, Absent = Red
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: Text(
                                            day.day.toString(),
                                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      );
                                    }
                                    return null;
                                  },
                                ),
                              ))
                          ),
                          SizedBox(height: 20),
                          const Divider(),
                          dataView(),
                          const Divider(),
                          Text(
                            "Attendance Time",
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 10),
                          Text(
                            "${DateFormat("EEE dd-MM-yyyy").format(_selectedDay.toLocal())}",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Obx(() => attendanceViewMode.dateAttendanceObserver.value.maybeWhen(
                            init: () => SizedBox(),
                            error: (sx) => SizedBox(),
                            loading: () => SizedBox(height: 200,child: Center(child: CircularProgressIndicator())),
                            success: (response){
                              final data = (response as DateAttendanceResponseModel);
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: data.data?.Table?.attlogs?.length ?? 0,
                                  itemBuilder: (context, index) {
                                    final time = data.data?.Table?.attlogs?[index];
                                    return data.data?.Table?.attlogs?.isEmpty == true ? dataView() : Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 5,vertical: 3),
                                      child: Container(decoration: BoxDecoration(borderRadius: BorderRadius.circular(15),color: CustomColors.primary.withOpacity(0.6)),child:
                                      Row(
                                        children: [
                                          SizedBox(width: 20),
                                          Icon(Icons.circle_sharp,size: 15,color: CustomColors.black),
                                          SizedBox(width: 10),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 15,vertical: 10),
                                            child: SizedBox(width:200,child: Text(time ?? "",textAlign: TextAlign.start,style: TextStyle(color: CustomColors.textColor,fontWeight: FontWeight.w600,fontSize: 20),)),
                                          ),
                                          SizedBox(width: 10),
                                        ],
                                      )),
                                    );
                                  },
                                ),
                              );
                            },
                              orElse: () => const SizedBox())
                          )
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget dataView() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Wrap(
        spacing: 20, // Horizontal spacing between items
        runSpacing: 10, // Vertical spacing between lines
        children: [
          _buildStatusItem(Icons.circle_sharp, CustomColors.present, "Present"),
          _buildStatusItem(Icons.circle_sharp, CustomColors.absent, "Absent"),
          _buildStatusItem(Icons.circle_sharp, CustomColors.weakOff, "Week Off"),
          _buildStatusItem(Icons.circle_sharp, CustomColors.leave, "Leave"),
          _buildStatusItem(Icons.circle_sharp, CustomColors.holiday, "Holiday"),
          _buildStatusItem(Icons.circle_sharp, CustomColors.halfDay, "Half Day"),
          _buildStatusItem(Icons.circle_sharp, CustomColors.onDuty, "On Duty"),
        ],
      ),
    );
  }

  Widget _buildStatusItem(IconData icon, Color color, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.symmetric(vertical:3),
          child: Text(
            text,
            style: TextStyle(
              color: CustomColors.textColor,
              fontWeight: FontWeight.w400,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }}

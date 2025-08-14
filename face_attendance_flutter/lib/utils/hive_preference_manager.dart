import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../request_model/attedance_request_model.dart';

class HivePreferenceManager {
  static const String _boxName = 'preferences';
  // static const String _attendanceBoxKey = 'pendingAttendanceStored';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_boxName);
  }

  Future<void> setValue(String key, dynamic value) async {
    var box = Hive.box(_boxName);
    await box.put(key, value);
  }

  dynamic getValue(String key) {
    var box = Hive.box(_boxName);
    return box.get(key);
  }

  Future<void> clearAll() async {
    await Hive.box(_boxName).clear();
  }

  Future<void> deleteReport() async {
    var box = await Hive.openBox(_boxName);
    await box.delete('ssoReportedData');
  }



  Future<void> addAttendance(MarkAttendanceRequestModel newModel,String key) async {
    List<MarkAttendanceRequestModel> list = await getAttendanceList(key);
    list.add(newModel);
    await saveAttendanceList(list,key);
  }

  Future<void> saveAttendanceList(List<MarkAttendanceRequestModel> list,String key) async {
    try {
      var box = Hive.box(_boxName);
      final newStringList = {"attendance":list.map((dataModel) => jsonEncode(dataModel.toJson())).toList()};
      await box.put(key, newStringList);
    } catch (e) {
      print("Error saving attendance list: $e");
    }
  }

  Future<List<MarkAttendanceRequestModel>> getAttendanceList(String key) async {
    try {
      var box = await Hive.openBox(_boxName);
      final storedData = box.get(key, defaultValue: {"attendance": []});

      List<String> jsonList = List<String>.from(storedData["attendance"] ?? []);
      return jsonList.map((jsonStr) => MarkAttendanceRequestModel.fromJson(jsonDecode(jsonStr))).toList();
    } catch (e) {
      print("Error retrieving attendance list: $e");
      return [];
    }
  }


  Future<void> removeAttendance(MarkAttendanceRequestModel modelToRemove,String key) async {
    List<MarkAttendanceRequestModel> list = await getAttendanceList(key);

    final index = list.indexWhere((model) =>
    model.empid == modelToRemove.empid &&
        model.attendanceDate == modelToRemove.attendanceDate &&
        model.reason == modelToRemove.reason
    );

    if (index != -1) {
      list.removeAt(index);
      await saveAttendanceList(list,key);
    } else {
      print("No matching item found.");
    }
  }



}

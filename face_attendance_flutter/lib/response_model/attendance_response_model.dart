import 'package:freezed_annotation/freezed_annotation.dart';


part 'attendance_response_model.freezed.dart';
part 'attendance_response_model.g.dart';


// @freezed
// class ReportDateModel with _$ReportDateModel{
//   const factory ReportDateModel({
//     String? employeeId,
//     String? employeeName,
//     List<String>? timeStamps,
//   }) = _ReportDateModel;
//
//   factory ReportDateModel.fromJson(Map<String, dynamic> json) =>
//       _$ReportDateModelFromJson(json);
// }

@freezed
class MarkAttendanceResponseModel with _$MarkAttendanceResponseModel{
  const factory MarkAttendanceResponseModel({
    @JsonKey(name: 'Error') @Default('') String? error,
    @JsonKey(name: 'Status') @Default('') String? status,
    @JsonKey(name: 'data') MarkAttendanceDataModel? data,
  }) = _MarkAttendanceResponseModel;

  factory MarkAttendanceResponseModel.fromJson(Map<String, dynamic> json) =>
      _$MarkAttendanceResponseModelFromJson(json);
}

@freezed
class MarkAttendanceDataModel with _$MarkAttendanceDataModel{
  const factory MarkAttendanceDataModel({
    @JsonKey(name: 'Status') @Default('') String? status,
    @JsonKey(name: 'Timestamp') @Default('') String? timeStamp,
    @JsonKey(name: 'Data') dynamic data,
  }) = _MarkAttendanceDataModel;

  factory MarkAttendanceDataModel.fromJson(Map<String, dynamic> json) => _$MarkAttendanceDataModelFromJson(json);
}

@freezed
class AttendanceResponseModel with _$AttendanceResponseModel {
  const factory AttendanceResponseModel({
    @JsonKey(name: 'Error') @Default('') String? error,
    @JsonKey(name: 'Status') @Default('') String? status,
    @JsonKey(name: 'data') AttendanceData? data,
  }) = _AttendanceResponseModel;

  factory AttendanceResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceResponseModelFromJson(json);
}

@freezed
class AttendanceData with _$AttendanceData {
  const factory AttendanceData({
    @JsonKey(name: 'Table') @Default([]) List<AttendanceRecord>? table,
  }) = _AttendanceData;

  factory AttendanceData.fromJson(Map<String, dynamic> json) =>
      _$AttendanceDataFromJson(json);
}

@freezed
class AttendanceRecord with _$AttendanceRecord {
  const factory AttendanceRecord({
    String? date,
    String? status,
  }) = _AttendanceRecord;

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      _$AttendanceRecordFromJson(json);
}

@Freezed()
class DateAttendanceResponseModel with _$DateAttendanceResponseModel{
  const factory DateAttendanceResponseModel({
    String? Error,
    DateAttendanceDataModel? data,
    String? Status,
  }) = _DateAttendanceResponseModel;

  factory DateAttendanceResponseModel.fromJson(Map<String, dynamic> json) => _$DateAttendanceResponseModelFromJson(json);
}

@Freezed()
class DateAttendanceDataModel with _$DateAttendanceDataModel{
  const factory DateAttendanceDataModel({
    TableAtalogsModel? Table,
  }) = _DateAttendanceDataModel;

  factory DateAttendanceDataModel.fromJson(Map<String, dynamic> json) => _$DateAttendanceDataModelFromJson(json);
}


@Freezed()
class TableAtalogsModel with _$TableAtalogsModel{
  const factory TableAtalogsModel({
    List<String>? attlogs,
  }) = _TableAtalogsModel;

  factory TableAtalogsModel.fromJson(Map<String, dynamic> json) => _$TableAtalogsModelFromJson(json);
}


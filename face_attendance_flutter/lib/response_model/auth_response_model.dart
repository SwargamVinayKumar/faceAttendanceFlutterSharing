import 'package:freezed_annotation/freezed_annotation.dart';


part 'auth_response_model.freezed.dart';
part 'auth_response_model.g.dart';




@Freezed()
class ValidVersionResponseModel with _$ValidVersionResponseModel{
  const factory ValidVersionResponseModel({
    int? status,
    String? message,
    List<String>? data
  }) = _ValidVersionResponseModel;

  factory ValidVersionResponseModel.fromJson(Map<String, dynamic> json) => _$ValidVersionResponseModelFromJson(json);
}



@Freezed()
class LabelValueModel with _$LabelValueModel{
  const factory LabelValueModel({
    String? label,
    String? value,
  }) = _LabelValueModel;

  factory LabelValueModel.fromJson(Map<String, dynamic> json) => _$LabelValueModelFromJson(json);
}



@freezed
class LoginResponseModel with _$LoginResponseModel {
  factory LoginResponseModel({
     String? status,
     String? reason,
     String? employeeId,
     String? employeeName,
     String? employeeDepartment,
     String? employeeDesignation,
     String? personnelArea,
     String? personnelSubArea,
     String? employeeGroup,
     String? employeeSubgroup,
     String? employeeType, // Employee or Supervisor
    String? employeeTemplate,
    String? employeePhoto,
    String? employeeStatus,
     String? passwordUpdated,
     String? selfEnrollment,
     String? takeAttendance,
     String? latitude,
     String? longitude,
    List<LocationModel>? locationList,
    TimingsModel? timings,
    String? cameraMode,
    String? livenessScore,
    String? versionNumber,
    String? supervisorEnrollment,
    List<EmployeeDataModel>? employeeList
  }) = _LoginResponseModel;

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseModelFromJson(json);
}

@Freezed()
class LocationModel with _$LocationModel{
  const factory LocationModel({
    String? latitude,
    String? longitude,
    String? radius
  }) = _LocationModel;

  factory LocationModel.fromJson(Map<String, dynamic> json) => _$LocationModelFromJson(json);
}

@Freezed()
class TimingsModel with _$TimingsModel{
  const factory TimingsModel({
    String? timingType,
    String? inTime,
    String? outTime,
    String? allowedInMinutes,
    String? allowedOutMinutes
  }) = _TimingsModel;

  factory TimingsModel.fromJson(Map<String, dynamic> json) => _$TimingsModelFromJson(json);
}


@Freezed()
class FetchEnrollmentsResponseModel with _$FetchEnrollmentsResponseModel{
  const factory FetchEnrollmentsResponseModel({
    String? status,
    String? reason,
    String? employeeId,
    List<EmployeeDataModel>? employeeList,
  }) = _FetchEnrollmentsResponseModel;

  factory FetchEnrollmentsResponseModel.fromJson(Map<String, dynamic> json) => _$FetchEnrollmentsResponseModelFromJson(json);
}

@Freezed()
class EmployeeDataModel with _$EmployeeDataModel{
  const factory EmployeeDataModel({
    String? departmentName,
    String? designation,
    String? template,
    String? photo,
    String? status,
    String? mobileNo,
    String? subStation,
    String? subDivision,
    String? name,
    String? id,
  }) = _EmployeeDataModel;

  factory EmployeeDataModel.fromJson(Map<String, dynamic> json) => _$EmployeeDataModelFromJson(json);
}

@Freezed()
class ChangePasswordResponseModel with _$ChangePasswordResponseModel{
  const factory ChangePasswordResponseModel({
    String? status,
    String? reason,
  }) = _ChangePasswordResponseModel;

  factory ChangePasswordResponseModel.fromJson(Map<String, dynamic> json) => _$ChangePasswordResponseModelFromJson(json);
}


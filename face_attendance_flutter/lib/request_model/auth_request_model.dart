import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_request_model.freezed.dart';
part 'auth_request_model.g.dart';



@Freezed()
class LoginRequestModel with _$LoginRequestModel{
  const factory LoginRequestModel({
    @JsonKey(name: 'mobile_number') required String mobileNumber,
    @JsonKey(name: 'mobile_device') required String mobileDevice,
    @JsonKey(name: 'mobile_version') required String mobileVersion,
    @JsonKey(name: 'mobile_appversion') required String mobileAppVersion,
    @JsonKey(name: 'employee_id') required String employeeId,
    required String imei
   }) = _LoginRequestModel;

  factory LoginRequestModel.fromJson(Map<String, dynamic> json) => _$LoginRequestModelFromJson(json);
}


@Freezed()
class ChangePasswordRequestModel with _$ChangePasswordRequestModel{
    const factory ChangePasswordRequestModel({
      required String employeeId,
      required String newPassword,
      required String oldPassword,
    }) = _ChangePasswordRequestModel;

factory ChangePasswordRequestModel.fromJson(Map<String, dynamic> json) => _$ChangePasswordRequestModelFromJson(json);
}

@Freezed()
class FetchEmployeeStatusRequestModel with _$FetchEmployeeStatusRequestModel{
    const factory FetchEmployeeStatusRequestModel({
      @JsonKey(name: 'employee_id') required String employeeId,
    }) = _FetchEmployeeStatusRequestModel;
  factory FetchEmployeeStatusRequestModel.fromJson(Map<String, dynamic> json) => _$FetchEmployeeStatusRequestModelFromJson(json);
}


@Freezed()
class UploadEnrollmentRequestModel with _$UploadEnrollmentRequestModel{
  const factory UploadEnrollmentRequestModel({
    required String employeeId,
    required String faceTemplate,
    required String idTemplate,
  }) = _UploadEnrollmentRequestModel;
  factory UploadEnrollmentRequestModel.fromJson(Map<String, dynamic> json) => _$UploadEnrollmentRequestModelFromJson(json);
}


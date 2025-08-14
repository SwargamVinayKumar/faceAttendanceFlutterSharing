import 'package:freezed_annotation/freezed_annotation.dart';

part 'enroll_request_model.freezed.dart';
part 'enroll_request_model.g.dart';



@Freezed()
class EnrollEmployeeRequestModel with _$EnrollEmployeeRequestModel{
  const factory EnrollEmployeeRequestModel({
    required String name,
    required String designation,
    required String department,
    required String personalArea,
    required String subPersonalArea,
    required String group,
    required String subGroup,
  }) = _EnrollEmployeeRequestModel;

  factory EnrollEmployeeRequestModel.fromJson(Map<String, dynamic> json) => _$EnrollEmployeeRequestModelFromJson(json);
}

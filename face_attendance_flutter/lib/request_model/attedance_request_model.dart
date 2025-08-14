import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';

part 'attedance_request_model.freezed.dart';
part 'attedance_request_model.g.dart';



@Freezed()
class MarkAttendanceRequestModel with _$MarkAttendanceRequestModel{
  const factory MarkAttendanceRequestModel({
    required String empid,
    @JsonKey(name: 'attendance_date') required String attendanceDate,
    required String latitude,
    required String longitude,
    required String geostatus,
    required String reason,
    required String inserteddate,
  }) = _MarkAttendanceRequestModel;

  factory MarkAttendanceRequestModel.fromJson(Map<String, dynamic> json) => _$MarkAttendanceRequestModelFromJson(json);
}

class MarkAttendanceRequestModelAdapter extends TypeAdapter<MarkAttendanceRequestModel> {
  @override
  final int typeId = 1; // Unique ID for Hive

  @override
  MarkAttendanceRequestModel read(BinaryReader reader) {
    return MarkAttendanceRequestModel(
      empid: reader.readString(),
      attendanceDate: reader.readString(),
      latitude: reader.readString(),
      longitude: reader.readString(),
      geostatus: reader.readString(),
      reason: reader.readString(),
      inserteddate: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, MarkAttendanceRequestModel obj) {
    writer.writeString(obj.empid);
    writer.writeString(obj.attendanceDate);
    writer.writeString(obj.latitude);
    writer.writeString(obj.longitude);
    writer.writeString(obj.geostatus);
    writer.writeString(obj.reason);
    writer.writeString(obj.inserteddate);
  }
}
// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_attendance.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StudentAttendanceAdapter extends TypeAdapter<StudentAttendance> {
  @override
  final int typeId = 1;

  @override
  StudentAttendance read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StudentAttendance(
      dailyRecords: (fields[2] as Map).cast<int, Week>(),
      studentId: fields[0] as String,
    );
  }

  @override
  void write(BinaryWriter writer, StudentAttendance obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.studentId)
      ..writeByte(2)
      ..write(obj.dailyRecords);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudentAttendanceAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

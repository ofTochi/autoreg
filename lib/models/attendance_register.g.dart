// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attendance_register.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AttendanceRegisterAdapter extends TypeAdapter<AttendanceRegister> {
  @override
  final int typeId = 0;

  @override
  AttendanceRegister read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AttendanceRegister(
      term: fields[0] as String,
      studentRecords: (fields[1] as Map).cast<String, StudentAttendance>(),
      masterTotalsPerWeek: (fields[2] as Map).cast<String, int>(),
    );
  }

  @override
  void write(BinaryWriter writer, AttendanceRegister obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.term)
      ..writeByte(1)
      ..write(obj.studentRecords)
      ..writeByte(2)
      ..write(obj.masterTotalsPerWeek);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceRegisterAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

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
      studentId: fields[0] as String,
      gender: fields[1] as String,
      dailyRecords: (fields[2] as Map).map((dynamic k, dynamic v) =>
          MapEntry(k as String, (v as Map).cast<String, int>())),
    );
  }

  @override
  void write(BinaryWriter writer, StudentAttendance obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.studentId)
      ..writeByte(1)
      ..write(obj.gender)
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

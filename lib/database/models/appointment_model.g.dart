// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppointmentModelAdapter extends TypeAdapter<AppointmentModel> {
  @override
  final int typeId = 3;

  @override
  AppointmentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppointmentModel(
      id: fields[0] as int?,
      patientName: fields[1] as String,
      patientPhone: fields[2] as String,
      patientDob: fields[3] as String,
      patientAddress: fields[4] as String,
      patientBloodGroup: fields[5] as String,
      visitReason: fields[6] as String,
      patientEmail: fields[7] as String?,
      doctorName: fields[8] as String,
      doctorDepartment: fields[9] as String,
      doctorImagePath: fields[10] as String?,
      appointmentDate: fields[11] as String,
      appointmentTime: fields[12] as String,
      doctorImageBytes: fields[14] as Uint8List?,
      status: fields[13] as String,
    );
  }

  @override
  void write(BinaryWriter writer, AppointmentModel obj) {
    writer
      ..writeByte(15)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.patientName)
      ..writeByte(2)
      ..write(obj.patientPhone)
      ..writeByte(3)
      ..write(obj.patientDob)
      ..writeByte(4)
      ..write(obj.patientAddress)
      ..writeByte(5)
      ..write(obj.patientBloodGroup)
      ..writeByte(6)
      ..write(obj.visitReason)
      ..writeByte(7)
      ..write(obj.patientEmail)
      ..writeByte(8)
      ..write(obj.doctorName)
      ..writeByte(9)
      ..write(obj.doctorDepartment)
      ..writeByte(10)
      ..write(obj.doctorImagePath)
      ..writeByte(11)
      ..write(obj.appointmentDate)
      ..writeByte(12)
      ..write(obj.appointmentTime)
      ..writeByte(13)
      ..write(obj.status)
      ..writeByte(14)
      ..write(obj.doctorImageBytes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppointmentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

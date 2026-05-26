// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'doctor_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DoctorModelAdapter extends TypeAdapter<DoctorModel> {
  @override
  final int typeId = 2;

  @override
  DoctorModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DoctorModel(
      id: fields[0] as int?,
      name: fields[1] as String?,
      department: fields[2] as String?,
      imagePath: fields[3] as String?,
      qualification: fields[4] as String?,
      age: fields[5] as int?,
      phone: fields[6] as int,
      biography: fields[7] as String?,
      fromTime: fields[8] as String?,
      toTime: fields[9] as String?,
      certificatePath: fields[10] as String?,
      isAvailable: fields[11] as bool,
      leaveStart: fields[12] as String?,
      leaveEnd: fields[13] as String?,
      shifts: (fields[14] as List?)?.cast<ShiftModel>(),
      imageBytes: fields[15] as Uint8List?,
      certificateBytes: fields[16] as Uint8List?,
    );
  }

  @override
  void write(BinaryWriter writer, DoctorModel obj) {
    writer
      ..writeByte(17)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.department)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.qualification)
      ..writeByte(5)
      ..write(obj.age)
      ..writeByte(6)
      ..write(obj.phone)
      ..writeByte(7)
      ..write(obj.biography)
      ..writeByte(8)
      ..write(obj.fromTime)
      ..writeByte(9)
      ..write(obj.toTime)
      ..writeByte(10)
      ..write(obj.certificatePath)
      ..writeByte(11)
      ..write(obj.isAvailable)
      ..writeByte(12)
      ..write(obj.leaveStart)
      ..writeByte(13)
      ..write(obj.leaveEnd)
      ..writeByte(14)
      ..write(obj.shifts)
      ..writeByte(15)
      ..write(obj.imageBytes)
      ..writeByte(16)
      ..write(obj.certificateBytes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DoctorModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

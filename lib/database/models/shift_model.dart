import 'package:hive/hive.dart';

part 'shift_model.g.dart';

@HiveType(typeId: 5)
class ShiftModel extends HiveObject {
  @HiveField(0)
  String fromTime;

  @HiveField(1)
  String toTime;

  @HiveField(2)
  String? shiftName;

  ShiftModel({
    required this.fromTime,
    required this.toTime,
    this.shiftName,
  });
}
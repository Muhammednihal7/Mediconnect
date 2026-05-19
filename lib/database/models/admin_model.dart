import 'package:hive/hive.dart';
part 'admin_model.g.dart';

@HiveType(typeId: 4)
class AdminModel extends HiveObject {
  @HiveField(0)
  String hospitalName;

  @HiveField(1)
  String password;

  @HiveField(2)
  String? imagePath;

  AdminModel({
    required this.hospitalName,
    required this.password,
    this.imagePath,
  });
}
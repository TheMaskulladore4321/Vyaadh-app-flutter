import 'user.dart';

class Worker extends User {
  String profession;
  int experience;
  List<String> certifications;

  Worker({
    required super.userId,
    required super.phoneNumber,
    required super.name,
    required super.email,
    super.rating,
    required super.location,
    required this.certifications,
    required this.experience,
    required this.profession,
  });
}
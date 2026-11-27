class User {
  String userId;
  String phoneNumber;
  String name;
  String email;
  double? rating;
  String location;

  User({
    required this.userId,
    required this.phoneNumber,
    required this.name,
    required this.email,
    this.rating,
    required this.location,
  });
}
import 'package:dio/dio.dart';

/// The sign-up payload, sent to the API as multipart form data.
class RegisterRequest {
  const RegisterRequest({
    required this.phone,
    required this.name,
    required this.email,
    required this.password,
    required this.age,
    this.imagePath,
    this.centerId = 1,
    this.cityId = 1,
  });

  final String phone;
  final String name;
  final String email;
  final String password;

  /// Age in full years; the API expects the age, not the birth date.
  final int age;

  /// Local path of the picked profile picture, if any.
  final String? imagePath;
  final int centerId;
  final int cityId;

  Future<FormData> toFormData() async => FormData.fromMap({
    if (imagePath != null) 'image': await MultipartFile.fromFile(imagePath!),
    'phone': phone,
    'name': name,
    'email': email,
    'password': password,
    'center_id': centerId,
    'city_id': cityId,
    'age': age,
    'registration_source': 'app',
  });

  @override
  String toString() =>
      'RegisterRequest(phone: $phone, name: $name, email: $email, '
      'age: $age, hasImage: ${imagePath != null})';
}

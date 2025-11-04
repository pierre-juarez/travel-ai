import 'package:travel_ai/features/auth/domain/entities/user.dart';

class UserModel extends User {
  UserModel({required super.id, required super.email, required super.name});

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(id: json['id'], email: json['email'], name: json['name']);

  Map<String, dynamic> toJson() => <String, dynamic>{'id': id, 'email': email, 'name': name};
}

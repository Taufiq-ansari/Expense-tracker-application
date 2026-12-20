class UsersModel {
  final String id;
  final String name;
  final String email;

  UsersModel({required this.id, required this.name, required this.email});

  // from json
  factory UsersModel.fromJson(Map<String, dynamic> json) {
    return UsersModel(id: json['id'], name: json["name"], email: json['email']);
  }

  // to map
  Map<String, dynamic> toMap() {
    return {"id": id, "name": name, 'email': email};
  }
}


// ignore_for_file: public_member_api_docs, sort_constructors_first
class UserModel {
  final String uid;
  final String username;
  final String email;
  UserModel({
    required this.uid,
    required this.username,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': uid,
      'username': username,
      'email': email,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['id'] as String,
      username: map['username'] as String,
      email: map['email'] as String,
    );
  }

}

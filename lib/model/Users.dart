import 'package:cloud_firestore/cloud_firestore.dart';

class Users {
  String id;
  String userName;
  String email;
  //String password;
  String role;
  String gambarUrl;
  Users({
    required this.id, 
    required this.userName, 
    required this.email, 
    //required this.password, 
    required this.role, 
    required this.gambarUrl,
    });

  factory Users.fromDocument(DocumentSnapshot doc) {
  return Users(
    id: doc.id, 
    userName: doc['userName']??'', 
    email: doc['email']??'', 
    //password: doc['password'], 
    role: doc['role']??'', 
    gambarUrl: doc['gambarUrl']??'', 
  );
}
}



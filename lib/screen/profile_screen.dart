import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/screen/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final user = FirebaseAuth.instance.currentUser;
  String nama = '';
  String email = '';
  String gambarUrl = '';

  @override
  void initState() {
    super.initState();
  }

  Future<void> loadData() async{
    if(user!= null){
      final doc = await FirebaseFirestore.instance
      .collection('Users')
      .doc(user!.uid)
      .get();

      final data = doc.data();
      if(data != null){
        setState(() {
          nama = data['fullname'] ?? 'Anonim';
          email = data['email'] ?? 'Anonim';
          gambarUrl = data['gambarUrl'] ?? '';
        });
      }
    }
  }

Future<void> signOut(BuildContext context) async{
  await FirebaseAuth.instance.signOut();
  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context) => LoginScreen()), (route) => false);
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(top: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: gambarUrl.isNotEmpty
                ? Image.memory(
                  base64Decode(gambarUrl),
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                )
                : Image.asset(
                  'assets/logo CV AJS.jpg',
                  width: 100,
                  height: 100,
                  fit: BoxFit.cover,
                ),
              ), 
              
              ),
              const SizedBox(height: 10),
              Text(nama,textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
              const SizedBox(height: 10),
              Text(email,textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
              const SizedBox(height: 10),
              
          ],
        ),
      ),
    );
  }
}
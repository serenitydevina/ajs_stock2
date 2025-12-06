import 'dart:async';

import 'package:ajs_stock2/screen/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState(){
    super.initState();
  
  Timer(Duration(seconds: 5), () async {
    
    final user = FirebaseAuth.instance.currentUser;
    if(user == null){
       Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen())
    );
    }else {
      final doc = await FirebaseFirestore.instance.collection('Users').doc(user.uid).get();
      final role = doc['role'];
      if(role == 'pimpinan'){
        Navigator.pushReplacementNamed(context, '/pimpinan');
      }else if(role == 'admin'){
        Navigator.pushReplacementNamed(context, '/admin');
      }else{
        Navigator.pushReplacementNamed(context, '/staffGudang');
      }
    }
  });
}
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromRGBO(253, 240, 213, 1.0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              child: Image.asset(
                'assets/logo CV AJS.jpg',
              width: 200,
              height: 200,
              ),
        ),
           const SizedBox(height: 16,),
            const Text(
              'AJS STOCK',
              style: TextStyle(
                fontFamily: 'Righteous',
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
    
  }
}
import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/screen/detailPelanggan_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final String role;
  const HomeScreen({super.key, required this.role});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
   final user = FirebaseAuth.instance.currentUser;
  String name = '';
  String userRole = '';
  //File? _image;
  String gambarUrl = '';

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

Future<void> loadUserData() async {
    if (user != null) {
      final doc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(user!.uid)
          .get();

      final data = doc.data();
      if (data != null) {
        setState(() {
          gambarUrl = data['gambarUrl'] ?? '';
          name = data['fullname'] ?? 'Anonim';
          userRole = data['role'] ?? widget.role;
        });
      }
     
    }
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(50.0),
            child: Container(
              width: double.infinity,
              //height: 180,
              //margin: EdgeInsets.all(8),
              padding: EdgeInsets.all(20),
              //alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color.fromRGBO(102, 155, 188, 1.0),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                ),
                ],
              ),
             
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Selamat Datang!', style: TextStyle(fontFamily: 'Righteous', fontSize: 15, fontWeight: FontWeight.bold),),
                    SizedBox(height: 13,),
                    Row(
                      children: [
                        // Padding(
                        //   padding: const EdgeInsets.all(8.0),
                        //   child: Text(widget.role, style: TextStyle(fontFamily: 'Righteous', fontSize: 20, fontWeight: FontWeight.bold),),
                        // ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0, right: 2.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child : gambarUrl.isNotEmpty 
                              ? Image.memory(
                                base64Decode(gambarUrl), 
                                width: 100, 
                                height: 100,
                                fit: BoxFit.cover,
                                ) //Gambar tersimpan di firestore
                                : Image.asset(
                                'assets/logo CV AJS.jpg', 
                                width: 100, 
                                height: 100,
                                fit: BoxFit.cover,)
                              ),
                          ),
                        ),
                          SizedBox(width: 12),
                                
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(name, style: TextStyle(fontFamily: 'Righteous', fontSize: 14, ),
                                ),
                                SizedBox(height: 10),
                                Text(userRole, style: TextStyle(fontFamily: 'Righteous', fontSize: 14),
                                ),
                              ],
                            ),
                            ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: 4),
          Row(
            //crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: (){
                     Navigator.of(context).pushReplacement(MaterialPageRoute(builder :(context) => DetailpelangganScreen(role: widget.role,),
                    ),
                    );
                    // Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => DetailpelangganScreen()));
                  },
                  icon: Icon(Icons.person),
                  label: Text('Pelanggan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                    foregroundColor:  Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 3,
                      iconSize: 20,
                      iconColor: Colors.white,
                      //padding: EdgeInsets.symmetric(horizontal: 8),
                      textStyle: TextStyle(
                        fontFamily: 'Righteous',
                        fontSize: 14,
                      ),
                  ),
                  ),
              ),
              //SizedBox(width: 4),
              SizedBox(
                height: 55,
                child: ElevatedButton.icon(onPressed: (){
                
                }, 
                icon: Icon(Icons.person), 
                label: Text('Supplier'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                  foregroundColor:  Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 3,
                    iconSize: 20,
                    iconColor: Colors.white,
                    //padding: EdgeInsets.symmetric(horizontal: 8),
                    textStyle: TextStyle(
                      fontFamily: 'Righteous',
                      fontSize: 14,
                    ),
                ),
                ),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
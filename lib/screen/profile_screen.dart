import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/screen/editProfil_screen.dart';
import 'package:ajs_stock2/screen/login_screen.dart';
import 'package:ajs_stock2/screen/manageAkun_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  final String role;
  const ProfileScreen({super.key, required this.role});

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
    loadData();
  }

  Future<void> loadData() async{
    if(user!= null){
      final doc = await FirebaseFirestore.instance
      .collection('Users')
      .doc(user!.uid)
      .get();

      if (!mounted) return;
      final data = doc.data();
      if(data != null){
        setState(() {
          nama = data['userName'] ?? 'Anonim';
          email = data['email'] ?? 'Anonim';
          gambarUrl = data['gambarUrl'] ?? '';
        });
      }
    }
  }

  Future<bool> _dialogSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Color.fromRGBO(102, 155, 188, 1.0),
        title: Text('Konfirmasi Log out', style: TextStyle(color:Color.fromRGBO(193, 18, 31, 1.0),),
        ),
        content: Text(
          'Apakah anda yakin ingin log out / akun keluar dari aplikasi ini?',
          style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0),),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Tidak', style: TextStyle(color: Color.fromRGBO(193, 18, 31, 1.0),),
            ),
          ),
          TextButton(
            onPressed: () { Navigator.pop(context, true);
            ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Anda berhasil Logout')),  
              );
            },
            child: Text('Ya', style: TextStyle(color:Color.fromRGBO(193, 18, 31, 1.0),),
            ),
          ),
        ]  
        ),
      );
   return confirm ?? false;
  }

Future<void> signOut(BuildContext context) async{

   if (!mounted) return;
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
            Center(
              child: Padding(
                padding: EdgeInsets.only(top: 50),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: gambarUrl.isNotEmpty
                  ? Image.memory(
                    base64Decode(gambarUrl),
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                  )
                  : Image.asset(
                    'assets/logo CV AJS.jpg',
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ), 
                ),
            ),
              const SizedBox(height: 10),
              Text(nama,textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
             // const SizedBox(height: 10),
              Text(email,textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),),
              const SizedBox(height: 10),
              const Divider(thickness: 1,),
              const SizedBox(height: 10),
              ListTile(
                leading: Icon(Icons.edit),
                title: Text('Edit Profile'),
                trailing: Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () async {
                  final result = await Navigator.push(context, 
                    MaterialPageRoute(builder: (context) => EditProfilScreen())
                    );
                    if(result == true){
                      await loadData();
                    }
                },
              ),
              const Divider(thickness: 1),
              const SizedBox(height: 5),
              Visibility(
                visible : widget.role == "pimpinan", 
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.account_circle),
                      title: Text('Atur Akun Pekerja'),
                      trailing: Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => ManageAkunScreen()));
                      }),
                      const Divider(thickness: 1),
                  ],
                ),
                ),
                const SizedBox(height: 5),
              ListTile(
                leading: Icon(Icons.logout, ),
                title: Text('Logout'),
                trailing: Icon(Icons.arrow_forward_ios, size: 16),
                // onTap: () => signOut(context),
                onTap: () async {
                 final confirm = await _dialogSignOut();
                 if(confirm == true){
                   await signOut(context);
              //      ScaffoldMessenger.of(context).showSnackBar(
              //   SnackBar(content: Text('Anda berhasil Logout')),  
              // );
                 }
                 //if(!mounted) return;
                },
              ),
          ],
        ),
      ),
    );
  }
}
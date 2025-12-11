import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditprofilScreenState();
}

class _EditprofilScreenState extends State<EditProfilScreen> {
  final TextEditingController _namaController = TextEditingController();
  String? gambar;
  File? _image;
  String? _base64Image;
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

@override
void initState(){
  super.initState();
  _loadData();
}

Future<void> _loadData() async{
  final doc = await FirebaseFirestore.instance
  .collection("Users")
  .doc(FirebaseAuth.instance.currentUser!.uid)
  .get();

  final data = doc.data();
  if(data != null){
    setState(() {
      _namaController.text = data['fullname'] ?? '';
      gambar = data['gambarUrl'] ?? '';
    });
  }
}

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if(pickedFile !=null){
      setState((){
        _image = File(pickedFile.path);
      });
    //   final bytes = await _image!.readAsBytes();
    // gambarUrl = base64Encode(bytes); // disimpan di variabel
      await _compressAndEncodeImage();
    }
    
  }

  Future<void> _compressAndEncodeImage() async {
    if(_image == null) return;
    final compressedImage = await FlutterImageCompress.compressWithFile(
      _image!.path,
      quality: 50,
    );
    if(compressedImage == null) return;
    setState(() {
      _base64Image = base64Encode(compressedImage);
    });
  }

  Future<void> _updateProfil() async{
    if(!_formKey.currentState!.validate()) return;

    final nama = _namaController.text.trim();
    String finalImage = _base64Image ?? gambar ?? '';

    await FirebaseFirestore.instance
    .collection('Users')
    .doc(FirebaseAuth.instance.currentUser!.uid)
    .update({
      'fullname': nama,
      'gambarUrl': finalImage,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Profil berhasil diupdate')),
    );
    Navigator.pop(context);
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
    );
  }
}
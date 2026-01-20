import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class TambahbrandScreen extends StatefulWidget {
  const TambahbrandScreen({super.key});

  @override
  State<TambahbrandScreen> createState() => _TambahbrandScreenState();
}

class _TambahbrandScreenState extends State<TambahbrandScreen> {
  File ? _image;
  String? _base64Image;
  final TextEditingController _namaController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  //bool _isUploading = false;
   final _formKey = GlobalKey<FormState>();
   bool _isLoading = false;
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if(pickedFile !=null){
      setState((){
        _image = File(pickedFile.path);
      });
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

   Future<bool> _cekDuplikat( String key) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Brand')
        //.where('nama', isEqualTo: nama )
        .where('key', isEqualTo: key)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> _tambahBrand() async {
    _formKey.currentState!.validate();
    //  if(_base64Image == null|| _namaController.text.isEmpty) return;
    //if(!_formKey.currentState!.validate()) return;
  //   if (_image == null) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text('Foto wajib diisi'),
  //       backgroundColor: Colors.red,
  //     ),
  //   );
  //   return; // STOP proses simpan
  // }

   //if (_formKey.currentState!.validate()) {

    if (_image == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Foto wajib diisi'),
        backgroundColor: Colors.red,
      ),
    );
    return; // STOP proses simpan
  }
  if(_isLoading) return;

  if(!_formKey.currentState!.validate() || _image == null) return;
  
  // if(!_formKey.currentState!.validate()) return;
  setState(() {
    _isLoading = true;

  });

  try{

  final uid = FirebaseAuth.instance.currentUser?.uid;
  final now = DateTime.now();
  if (uid == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('User not found')),
    );
    return;
  }
  // if (_image == null) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('Foto wajib diisi'),
  //       backgroundColor: Colors.red,
  //     ),
  //   );
  //   return; // STOP proses simpan
  // }
  //  if (_image == null) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text('Foto wajib diisi'),
  //       backgroundColor: Colors.red,
  //     ),
  //   );
  //   return; // STOP proses simpan
  // }

  
    final nama = _namaController.text.trim();
    final key = nama.toLowerCase();

  //    if (_image == null) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('Foto wajib diisi'),
  //       backgroundColor: Colors.red,
  //     ),
  //   );
  //   return; // STOP proses simpan
  // }

     if (await _cekDuplikat(key)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Brand ini sudah ada')),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('Brand').add({
      'nama': nama,
      "key" : nama.toLowerCase(),
      'gambarUrl': _base64Image,
      'createdAt': now,
      'userId': uid,
      'isActive' : true,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Brand berhasil ditambahkan')),
    );
    Navigator.pop(context);
  //}
  }catch (e){
    ScaffoldMessenger.of(context). showSnackBar(
      SnackBar(content: Text("Gagal Menambah: $e"))
    );
  } finally{
    setState(() {
      _isLoading = false;
    });
  }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
            },
          icon: Icon(Icons.arrow_back, color: Colors.black,),
        ),
        title: Text('Tambah Brand', style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        padding : EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                height: 143,
                decoration: BoxDecoration(
                  color: Colors.grey,
                ),
                alignment: Alignment.center,
                child: _image == null
                    ? Text('')
                    : Image.file(_image!, height: 143, width: double.infinity, fit: BoxFit.cover,),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
              onPressed: (){
                _pickImage(ImageSource.gallery);
              },
              
              icon: Icon(Icons.upload, color: Colors.white),
              label: Text("Upload Foto", style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
              ),
            ),
            SizedBox(height: 16),
            TextFormField(
              controller: _namaController,
              decoration: InputDecoration(
                labelText: 'Nama Brand',
                labelStyle: TextStyle(color: Colors.black),
                hintText: 'Masukkan Nama',
                hintStyle: TextStyle(color: Colors.black),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color : Colors.black),
                ),
                focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                  suffixIcon: IconButton(
                      onPressed: (){
                        _namaController.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),  
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Harap isi nama brand';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: (){
                _isLoading? null : _tambahBrand();
              }, 
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white,) :
              Text("Submit", style: TextStyle(color: Colors.white)), 
              style: ElevatedButton.styleFrom(backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.0),
                ),
                padding: EdgeInsets.symmetric(horizontal: 50.0, vertical: 16.0),), 
              )
            ],
              ),
        ),
      ),
    );
  }
  }

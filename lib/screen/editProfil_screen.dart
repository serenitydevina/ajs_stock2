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
    Future.microtask(() async {
      await _loadData();
    });
    //_loadData();
}

Future<void> _loadData() async{
  final doc = await FirebaseFirestore.instance
  .collection("Users")
  .doc(FirebaseAuth.instance.currentUser!.uid)
  .get();

  final data = doc.data();
  if(data != null){
    if (!mounted) return;
    setState(() {
      _namaController.text = data['userName'] ?? '';
      gambar = data['gambarUrl'] ?? '';
    });
  }
}

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if(pickedFile !=null){
      setState((){
        if (!mounted) return;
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
    //final base64 = base64Encode(compressedImage);
    if (!mounted) return;
    setState(() {
      _base64Image = base64Encode(compressedImage);
      gambar = _base64Image;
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
      'userName': nama,
      'gambarUrl': finalImage,
    });

     if (!mounted) return;
  setState(() {
    gambar = finalImage;  
  });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Profil berhasil diupdate')),
    );
    Navigator.pop(context,true);
    //_loadData();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text('Edit Profil'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          ), 
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                
                margin: EdgeInsets.only(top: 50),
                alignment: Alignment.center,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: _image != null
                      ? Image.file(_image!, height: 200, width: 200, fit: BoxFit.cover,)
                      : (gambar != null && gambar!.isNotEmpty
                      ? Image.memory(
                        base64Decode(gambar!),
                        height: 200,
                        width: 200,
                        fit: BoxFit.cover,
                      )
                      : Image.asset(
                        'assets/logo CV AJS.jpg',
                        height: 200,
                        width: 200,
                        fit: BoxFit.cover,
                      )
                      ),
                    ),
                    Positioned(
                      bottom: -8,
                      right: -8,
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color.fromRGBO(193, 18, 31, 1.0),
                        ),
                        child: IconButton(
                          icon: Icon(
                            Icons.edit,
                            color: Colors.white,
                          ),
                          onPressed: () => _pickImage(ImageSource.gallery),
                        ),
                      ),
                    )
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _namaController,
                        decoration: InputDecoration(
                          labelText: 'Nama',
                          border: OutlineInputBorder(),
                          //suffixIcon: IconButton(onPressed: _namaController.clear, icon: Icon(Icons.cancel_outlined)),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama tidak boleh kosong';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),

                            ),
                            onPressed: _updateProfil,
                            child: Text('Simpan', style: TextStyle(color: Colors.white),),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),)
            ],
          ),
        ),
      ),
    );
  }
}
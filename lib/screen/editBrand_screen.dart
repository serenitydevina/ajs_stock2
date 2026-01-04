import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/model/brand.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class EditBrandScreen extends StatefulWidget {
  final Brand brand;
  const EditBrandScreen({super.key, required this.brand});

  @override
  State<EditBrandScreen> createState() => _EditbrandScreenState();
}

class _EditbrandScreenState extends State<EditBrandScreen> {
  File ? _image;
  String? _base64Image;
 String? gambar;
  final TextEditingController _namaController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  //bool _isUploading = false;
   final _formKey = GlobalKey<FormState>();

   @override 
   void initState() {
     super.initState();
     _loadData();
   }

   Future<void> _loadData() async{
  final doc = await FirebaseFirestore.instance
  .collection('Brand')
  .doc(widget.brand.id)
  .get();

  final data = doc.data();
  if (!mounted) return;
  if (data != null) {
    setState(() {
      _namaController.text = data['nama'] ?? '';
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
    if (!mounted) return;
    setState(() {
      _base64Image = base64Encode(compressedImage);
    });
  }

  Future<bool> _cekDuplikat(String key) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Brand')
        .where('key', isEqualTo: key)
        .get();
    // return snapshot.docs.isNotEmpty;
     //return snapshot.docs.any((doc) => doc.id != widget.brand.id);
     for (var doc in snapshot.docs) {
    if (doc.id != widget.brand.id) {
      return true; // ada brand lain yang identik
    }
  }
  return false;
  }

 Future<void> _updateBrand() async {

  if (!_formKey.currentState!.validate()) {
    return;
  }

  final nama = _namaController.text.trim();
   String finalImage = _base64Image ?? gambar ?? '';
   final key = nama.toLowerCase();

  // cek duplikat
  if (nama == widget.brand.nama) {
    await FirebaseFirestore.instance
        .collection('Brand')
        .doc(widget.brand.id)
        .update({
      'nama': nama,
      'gambarUrl': finalImage,
    });

    if (!mounted) return;
    // ScaffoldMessenger.of(context).showSnackBar(
    //   SnackBar(content: Text('Brand berhasil diupdate')),
    // );

    Navigator.pop(context);
    return;
  }

  // Jika nama berubah, baru cek duplikat
  if (await _cekDuplikat(key)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Brand ini sudah ada')),
    );
    return;
  }
  await FirebaseFirestore.instance
      .collection('Brand')
      .doc(widget.brand.id)
      .update({
    'nama': nama,
    'gambarUrl': finalImage,
  });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Brand berhasil diupdate')),
    );
    
  Navigator.pop(context, );
  
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Edit Brand"),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
            }, 
            icon: Icon(Icons.arrow_back, color: Colors.black,)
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
                child: ClipRRect(
                   borderRadius: BorderRadius.circular(8),
                  child: _image != null 
                  ? Image.file(_image!, fit: BoxFit.cover) 
                  : (gambar != null && gambar!.isNotEmpty
          ? Image.memory(
              base64Decode(gambar!),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            )
          : Icon(Icons.image_not_supported, size: 50))
                  ),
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
                labelText: 'Nama',
                border: OutlineInputBorder(
                  borderSide: BorderSide(color : Colors.black),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color : Colors.black),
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
                  return 'Harap isi nama brand terlebih dahulu';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: (){
                _updateBrand();
                //Navigator.of(context).pop();
              },
              child: Text('Simpan', style: TextStyle(color: Colors.white),), 
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                 
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

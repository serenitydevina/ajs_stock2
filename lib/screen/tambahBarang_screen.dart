import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/model/brand.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class TambahBarangScreen extends StatefulWidget {
  final Brand brand;
  const TambahBarangScreen({super.key,required this.brand});

  @override
  State<TambahBarangScreen> createState() => _TambahbarangScreenState();
}

class _TambahbarangScreenState extends State<TambahBarangScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _kategoriController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _stokController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  File? _image;
  String? _base64Image;
  final ImagePicker _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  String? _selectedBrand;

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
  
  Future<bool> _cekDuplikat(String nama) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Barang')
        .where('nama', isEqualTo: nama)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> _tambahBarang() async{
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final now = DateTime.now();
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User not found')),
      );
      return;
    }
    if(_formKey.currentState!.validate()){
      final nama = _namaController.text.trim();
      final kategori = _kategoriController.text.trim();
      final harga = _hargaController.text.trim();
      final lokasi = _lokasiController.text.trim();
      final stok = _stokController.text.trim();
      final deskripsi = _deskripsiController.text.trim();
      final brand = _selectedBrand;

      if(await _cekDuplikat(nama)){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Barang ini sudah ada')),
        );
        return;
      }

      await FirebaseFirestore.instance.collection('Barang').add({
        'nama': nama,
        'kategori': kategori,
        'harga': harga,
        'lokasi': lokasi,
        'stok': stok,
        'deskripsi': deskripsi,
        'brandId': widget.brand.id,
        'gambarUrl': _base64Image,
        'createdAt': now,
        'userId': uid,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data Barang berhasil ditambahkan")),
      );
      Navigator.pop(context);
    }

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Tambah Barang'),
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
            },
          icon: Icon(Icons.arrow_back, color: Colors.black,),
        ),
      ),
      body: SingleChildScrollView(
          padding: EdgeInsets.all(16),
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
                  onPressed: () {
                    _pickImage(ImageSource.gallery);
                  },
                  icon: Icon(Icons.upload, color: Colors.white,),
                  label: Text("Upload Foto", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                  ),
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Barang / Kode Barang',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Masukkan Nama atau Kode Barang',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: (){
                        _namaController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, 
                      color: Colors.black,
                    ),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Nama barang harus diisi';
                    }
                    return null;
                  },
                ),
                // TextFormField(
                //   controller: _kategoriController,
                //   decoration: const InputDecoration(labelText: 'Kategori'),
                //   validator: (value) {
                //     if (value == null || value.isEmpty) {
                  
                // }})
              ],
            )
          ),
      ),
      
    );
  }
}
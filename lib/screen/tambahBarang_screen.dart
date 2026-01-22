import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/model/brand.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class TambahBarangScreen extends StatefulWidget {
  //final Brand brand;
  const TambahBarangScreen({super.key,});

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
  String? _selectedBrandnama;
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

  String extractKey(String input) {
    return input.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
  }
  
  Future<bool> _cekDuplikat(String key) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Barang')
        .where('key', isEqualTo: key)
        .get();
    return snapshot.docs.isNotEmpty;
  }

  Future<void> _tambahBarang() async{
    
    _formKey.currentState!.validate();
    if (_image == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto wajib diisi'),
        backgroundColor: Colors.red,
      ),
    );
    return; // STOP proses simpan
  }
  if(_isLoading) return;

  if(!_formKey.currentState!.validate() || _image == null) return;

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
    //if(_formKey.currentState!.validate()){
      final nama = _namaController.text.trim();
      final key = extractKey(nama);
      final kategori = _kategoriController.text.trim();
      final harga = _hargaController.text.trim();
      final lokasi = _lokasiController.text.trim();
      final stok = int.tryParse(_stokController.text.trim()) ?? 0;
      final deskripsi = _deskripsiController.text.isEmpty ? '-' :
      _deskripsiController.text.trim();
      final brand = _selectedBrand;
      final brandNama = _selectedBrandnama;

      if (_image == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Foto wajib diisi'),
        backgroundColor: Colors.red,
      ),
    );
    return; // STOP proses simpan
  }

      if(await _cekDuplikat(key)){
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Barang ini sudah ada')),
        );
        return;
      }

      await FirebaseFirestore.instance.collection('Barang').add({
        'nama': nama,
        'key':extractKey(nama),
        'kategori': kategori,
        'harga': harga,
        'lokasi': lokasi,
        'stok': stok,
        'deskripsi': deskripsi,
       // 'brandId': widget.brand.id,
        'brandId' : brand,
        'brandNama': brandNama,
        'gambarUrl': _base64Image,
        'createdAt': now,
        'userId': uid,
        //'notifikasi' : false,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data Barang berhasil ditambahkan")),
      );
      Navigator.pop(context);
    //}
} catch (e){
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Gagal menambah: $e'))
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
                SizedBox(height: 16),
                Padding(
                  padding: EdgeInsets.all(2),
                  child: StreamBuilder<QuerySnapshot>(
                    stream: 
                      FirebaseFirestore.instance.collection('Brand').where('isActive', isEqualTo: true).snapshots(), 
                    builder: (context, snapshot){
                      if(!snapshot.hasData){
                        return  CircularProgressIndicator();
                      }
                      final docs = snapshot.data!.docs;

                      return DropdownButtonFormField2<String>(
                        //value: widget.brand.id,
                        //disabledHint: Text(widget.brand.nama),
                        isExpanded: true,
                        isDense: false,
                        decoration: InputDecoration(
                          labelText: 'Brand',
                          hintText: 'Pilih Brand',
                          labelStyle: TextStyle(color: Colors.black),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide(color: Colors.black),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        items: docs.map((doc){
                          return DropdownMenuItem(
                            value: doc.id,
                             child: Text(doc['nama']),
                             onTap: () => setState(() {
                               _selectedBrandnama = doc['nama'];
                             }),
                          );
                        }).toList(), 
                        onChanged:
                        (value){
                          setState(() {
                            _selectedBrand = value!;
                          });
                        },
                        //null, // disable, tidak bisa pilih
                        validator: (value) {
                          if(value == null || value.isEmpty){
                            return 'Brand harus diisi';
                          }
                          return null;
                        },
                        dropdownStyleData: DropdownStyleData(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                        ),
                        ),
                        menuItemStyleData: MenuItemStyleData(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          ),
                        );
                    }
                    ),
                  ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _kategoriController,
                  decoration: InputDecoration(
                    labelText: 'Kategori',
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: 'mis : kalkulator, lakban, dll',
                    hintStyle: const TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.black),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _kategoriController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, 
                      color: Colors.black,
                    ),
                    ),
                    ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Kategori harus diisi";
                }
                return null;
                }
                ),

                SizedBox(height: 16),
                TextFormField(
                  keyboardType: TextInputType.number,
                  controller: _hargaController,
                  decoration: InputDecoration(
                    labelText: 'Harga',
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: 'Harga per buah',
                    hintStyle: const TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.black),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _hargaController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, 
                      color: Colors.black,
                    ),
                    ),
                    ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Harga harus diisi";
                }
                return null;
                }
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _lokasiController,
                  decoration: InputDecoration(
                    labelText: 'Lokasi',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Ada di gudang mana (gudang 1 / gudang 2)?',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.black),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _lokasiController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, 
                      color: Colors.black,
                    ),
                    ),
                    ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Lokasi harus diisi";
                }
                return null;
                }
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _stokController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Jumlah Stok',
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: 'Jumlah Stok saat ini',
                    hintStyle: const TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Colors.black),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _stokController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, 
                      color: Colors.black,
                    ),
                    ),
                    ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "jumlah stok harus diisi";
                }
                return null;
                }
                ),
                SizedBox(height: 16),
                
                SizedBox(height: 16),
                TextField(
                  controller: _deskripsiController,
                  maxLines: 5,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Deskripsi",
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                      )
                    ),
                    
                  ),
                  
                ),
                const SizedBox(height: 16,),
                ElevatedButton(
                  onPressed: (){
                   _isLoading?null: _tambahBarang();
                  }, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                  ),
                  child: _isLoading ? const CircularProgressIndicator(color: Colors.white,) : 
                  Text('Tambah', style: TextStyle(color: Colors.white),
                  ),
                  ),
              ],
            )
          ),
      ),
      
    );
  }
}
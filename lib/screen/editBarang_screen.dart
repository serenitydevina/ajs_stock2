import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/model/barang.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class EditBarangScreen extends StatefulWidget {
  final Barang barang;
  const EditBarangScreen({super.key, required this.barang});

  @override
  State<EditBarangScreen> createState() => _EditbarangScreenState();
}

class _EditbarangScreenState extends State<EditBarangScreen> {
  File? _image;
  String? _base64Image;
  String? gambar;
  String? _selectedBrand;
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _kategoriController = TextEditingController();
  final TextEditingController _hargaController = TextEditingController();
  final TextEditingController _lokasiController = TextEditingController();
  final TextEditingController _stokController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadData();
    // _namaController.text = widget.barang.nama;
    // _kategoriController.text = widget.barang.kategori;
    // _hargaController.text = widget.barang.harga.toString();
    // _lokasiController.text = widget.barang.lokasi;
    // _stokController.text = widget.barang.stok.toString();
    // _deskripsiController.text = widget.barang.deskripsi;
    // gambar = widget.barang.gambarUrl;
  }

  Future<void> _loadData()async {
    final doc = await FirebaseFirestore.instance
    .collection('Barang')
    .doc(widget.barang.id)
    .get();

    final data = doc.data();
    if(!mounted) return;
    if(data != null){
      setState(() {
      _namaController.text = data['nama'] ?? '';
      _kategoriController.text = data['kategori'] ?? '';
      _hargaController.text = data['harga'].toString() ?? '';
      _lokasiController.text = data['lokasi'] ?? '';
      _stokController.text = data['stok'].toString() ?? '';
      _deskripsiController.text = data['deskripsi'] ?? '';
      gambar = data['gambarUrl'] ?? '';
      _selectedBrand = data['brandId'] ?? '';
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

  String extractKey(String input) {
    return input.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
  }


  Future<bool> _cekDuplikat(String key) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Barang')
        .where('key', isEqualTo: key)
        .get();
    for(var doc in snapshot.docs){
      if(doc.id != widget.barang.id){
        return true;
      }
    }
    return false;
  }

  Future<void> _updateBarang() async {
    if (!_formKey.currentState!.validate()) {
      return;
  }
  final newNama = _namaController.text.trim();
  final key = extractKey(newNama);
  final newKategori = _kategoriController.text.trim();
  final newHarga = _hargaController.text.trim();
  final newLokasi = _lokasiController.text.trim();
  final newStok = _stokController.text.trim();
  final newDeskripsi = _deskripsiController.text.trim();
  final newBrand = _selectedBrand;
  String finalGambarUrl = _base64Image?? gambar ?? '';

  if(newNama == widget.barang.nama ){
    await FirebaseFirestore.instance
    .collection('Barang')
    .doc(widget.barang.id)
    .update({
      'nama': newNama,
      'kategori': newKategori,
      'harga': newHarga,
      'lokasi': newLokasi,
      'stok': int.parse(newStok),
      'deskripsi': _deskripsiController.text.isEmpty ? '-' : newDeskripsi,
      'brandId': newBrand,
      'gambarUrl': finalGambarUrl,
    });
     if (!mounted) return;
      //Navigator.pop(context);
        //Navigator.of(context).pop();
        // return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Data Barang berhasil diperbarui")),
    );
    Navigator.of(context).pop();
    return;
  }

  if(await _cekDuplikat(key)){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Barang ini sudah ada")),
    );
    return;
  }
  //Navigator.pop(context);
  await FirebaseFirestore.instance
      .collection('Barang')
      .doc(widget.barang.id)
      .update({
      'nama': newNama,
      'kategori': newKategori,
      'harga': newHarga,
      'lokasi': newLokasi,
      'stok': int.tryParse(_stokController.text.trim()) ?? 0,
      'deskripsi': _deskripsiController.text.isEmpty ? '-' : newDeskripsi,
      'brandId': newBrand,
      'gambarUrl': finalGambarUrl,
  });

  if (!mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Data Barang berhasil diperbarui")),
  );
  Navigator.of(context).pop();
  
 //Versi ke2 : 
  //  // Cek duplikat hanya jika nama berubah
  // if (newNama != widget.barang.nama) {
  //   if (await _cekDuplikat(key)) {
  //     if (!mounted) return;

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text("Barang ini sudah ada"),
  //       ),
  //     );
  //     return;
  //   }
  // }

  // try {
  //   await FirebaseFirestore.instance
  //       .collection('Barang')
  //       .doc(widget.barang.id)
  //       .update({
  //     'nama': newNama,
  //     'key': key,
  //     'kategori': newKategori,
  //     'harga': newHarga,
  //     'lokasi': newLokasi,
  //     'stok': int.tryParse(newStok) ?? 0,
  //     'deskripsi': newDeskripsi.isEmpty ? '-' : newDeskripsi,
  //     'brandId': newBrand,
  //     'gambarUrl': finalGambarUrl,
  //   });

  //   if (!mounted) return;

  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text("Data Barang berhasil diperbarui"),
  //     ),
  //   );

  //   Navigator.of(context).pop(true);
  // } catch (e) {
  //   if (!mounted) return;

  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text("Gagal memperbarui barang: $e"),
  //     ),
  //   );
  // }

  //Navigator.of(context).pop();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: (){
            Navigator.of(context).pop();
          }, 
          icon: Icon(Icons.arrow_back, color: Colors.black),
          ),
        title: Text("Edit Barang", style: TextStyle(color: Colors.black),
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
                  )
                  : Icon(Icons.image, size: 50,)
                  ),
                ),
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
                      FirebaseFirestore.instance.collection('Brand').orderBy('nama', descending: false).snapshots(), 
                    builder: (context, snapshot){
                      if(!snapshot.hasData){
                        return  CircularProgressIndicator();
                      }
                      final docs = snapshot.data!.docs;

                      return DropdownButtonFormField2<String>(
                        value: _selectedBrand,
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
                          final bool isActive = doc['isActive']?? true;
                          return DropdownMenuItem(
                            value: doc.id,
                            enabled: isActive || doc.id == _selectedBrand,
                             child: Text( isActive ? doc['nama'] :
                              '${doc['nama']} (Tidak Aktif)',
                              style: TextStyle(
                                color: isActive ? Colors.black : Colors.grey
                              )),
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
                    hintText: 'Masukkan Nama atau Kode Barang',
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
                      return "Kategori harus diisi";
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
                    )
                  ),
                ),
                const SizedBox(height: 16,),
                ElevatedButton(
                  onPressed: (){
                    _updateBarang();
                  }, 
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    padding: EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                  ),
                  child: Text('Update', style: TextStyle(color: Colors.white),
                  ),
                  ),
              ],
            )
          ),
      ),
    );
  }
}
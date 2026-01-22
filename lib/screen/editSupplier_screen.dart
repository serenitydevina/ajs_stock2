import 'package:ajs_stock2/model/supplier.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class EditSupplierScreen extends StatefulWidget {
  final Supplier supplier;
  const EditSupplierScreen({super.key, required this.supplier});

  @override
  State<EditSupplierScreen> createState() => _EditsupplierScreenState();
}

class _EditsupplierScreenState extends State<EditSupplierScreen> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _alamatController = TextEditingController();
  final TextEditingController _telpController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  //String? _selectedBrand;
  List<String> _selectedBrands = [];
  List<String> _selectedBrandnama = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    // _namaController.text = widget.supplier.nama;
    // _alamatController.text = widget.supplier.alamat;
    // _telpController.text = widget.supplier.telp;
    // _selectedBrand = widget.supplier.brandId;
  }

  Future<void> _loadData() async {
    final doc =
        await FirebaseFirestore.instance
            .collection('Supplier')
            .doc(widget.supplier.id)
            .get();

    final data = doc.data();
    if (!mounted) return;
    if (data != null) {
      _namaController.text = data['nama'] ?? '';
      _alamatController.text = data['alamat'] ?? '';
      _telpController.text = data['telp'] ?? '';
      //_selectedBrands = data['brandId'] ?? '';
      _selectedBrands = List<String>.from(data['brandId'] ?? []);
      _selectedBrandnama = List<String>.from(data['brandNama'] ?? []);
    }
    assert(_selectedBrands.length == _selectedBrandnama.length);
  }
  // Future<bool> _cekDuplikat(String nama, String alamat, String telp) async {
  //   final snapshot = await FirebaseFirestore.instance
  //       .collection('Supplier')
  //       .where('nama', isEqualTo: nama)
  //       .where('alamat', isEqualTo: alamat)
  //       .where('telp', isEqualTo: telp)
  //       .get();

  //   return snapshot.docs.isNotEmpty;
  // }
  String extractKey(String input) {
    return input.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
  }

  //   Future<bool> _cekDuplikat(String nama, String alamat, String telp) async {
  //   final snapshot = await FirebaseFirestore.instance
  //       .collection('Supplier')
  //       .where('nama', isEqualTo: nama)
  //       .where('alamat', isEqualTo: alamat)
  //       .where('telp', isEqualTo: telp)
  //       .get();

  //   //jika ada data tetapi bukan dirinya sendiri → duplikat
  //   for (var doc in snapshot.docs) {
  //     if (doc.id != widget.supplier.id) {
  //       return true; // ada supplier lain yang identik
  //     }
  //   }
  //   return false; // tidak ada duplikat
  //    //return snapshot.docs.any((doc) => doc.id != widget.supplier.id);
  // }

  Future<bool> _cekDuplikat(String key) async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('Supplier')
            .where('key', isEqualTo: key)
            .get();

    //jika ada data tetapi bukan dirinya sendiri → duplikat
    for (var doc in snapshot.docs) {
      if (doc.id != widget.supplier.id) {
        return true; // ada supplier lain yang identik
      }
    }
    return false; // tidak ada duplikat
    //return snapshot.docs.any((doc) => doc.id != widget.supplier.id);
  }

  Future<void> _updateData() async {

    _formKey.currentState!.validate();

  if(_selectedBrands.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Minimal pilih 1 brand')),
      );
      return;
    }
    if(_isLoading) return;
    if(!_formKey.currentState!.validate()|| _selectedBrands.isEmpty) return;
  //if(!_formKey.currentState!.validate()) return;
  setState(() {
    _isLoading = true;

  });
    final newNama = _namaController.text.trim();
    final newBrand = _selectedBrands;
    final newBrandnama = _selectedBrandnama;
    final newAlamat = _alamatController.text.trim();
    final newTelp = _telpController.text.trim();

    if (_formKey.currentState!.validate()) {
      final nama = _namaController.text.trim();
      final brand = _selectedBrands;
      final brandnama = _selectedBrandnama;
      final alamat = _alamatController.text.trim();
      final telp = _telpController.text.trim();
      final key = extractKey(nama);

      if (nama == widget.supplier.nama) {
        await FirebaseFirestore.instance
            .collection('Supplier')
            .doc(widget.supplier.id)
            .update({
              'nama': nama,
              'brandId': newBrand,
              'brandNama': newBrandnama,
              'alamat': _alamatController.text.isEmpty ? '-' : newAlamat,
              'telp': _telpController.text.isEmpty ? '-' : newTelp,
            });

        if (!mounted) return;

        Navigator.pop(context);
        return;
      }

      if (await _cekDuplikat(key)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Supplier ini sudah ada')));
        return;
      }

      await FirebaseFirestore.instance
          .collection('Supplier')
          .doc(widget.supplier.id)
          .update({
            'nama': newNama,
            'brandId': newBrand,
            'brandNama': newBrandnama,
            'alamat': _alamatController.text.isEmpty ? '-' : newAlamat,
            'telp': _telpController.text.isEmpty ? '-' : newTelp,
          });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data Supplier berhasil diperbarui")),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Edit Supplier', style: TextStyle(color: Colors.black)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: TextFormField(
                  controller: _namaController,
                  decoration: InputDecoration(
                    labelText: 'Nama Supplier',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Nama Usaha / Individu',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _namaController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, color: Colors.black),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harap di isi!';
                    }
                    return null;
                  },
                ),
              ),
              //SizedBox(height: 10,),
              FormField<List<String>>(
                initialValue: _selectedBrands,
                builder: (state) {
                  return Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: StreamBuilder<QuerySnapshot>(
                      stream:
                          FirebaseFirestore.instance
                              .collection('Brand')
                              .orderBy('nama', descending: false)
                              .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return CircularProgressIndicator();
                        }

                        final docs = snapshot.data!.docs;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pilih Brand',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            SizedBox(height: 8),

                            ...docs.map((doc) {
                              final brandId = doc.id;
                              final brandName = doc['nama'];
                              final isActive = doc['isActive'] ?? true;

                              return CheckboxListTile(
                                title: Text(
                                  isActive
                                      ? brandName
                                      : '${brandName} (Tidak Aktif)',
                                  style: TextStyle(
                                    color:
                                        isActive ? Colors.black : Colors.grey,
                                  ),
                                ),
                                value: _selectedBrands.contains(brandId),
                                enabled: isActive,
                                onChanged: (isChecked) {
                                  setState(() {
                                    if (isChecked == true) {
                                      if(!_selectedBrands.contains(brandId)){

                                      
                                      _selectedBrands.add(brandId);
                                      _selectedBrandnama.add(brandName);
                                      }
                                    } else {
                                      final index = _selectedBrands.indexOf(brandId);
                                      if(index != -1){
                                        
                                      
                                      _selectedBrands.remove(brandId);
                                      _selectedBrandnama.remove(brandName);
                                      }
                                    }
                                  });
                                },
                              );
                            }).toList(),
                          ],
                        );
                      },
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: TextFormField(
                  controller: _alamatController,
                  decoration: InputDecoration(
                    labelText: 'Alamat',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Lokasi tempat supplier',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _alamatController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, color: Colors.black),
                    ),
                  ),
                  // validator: (value) {
                  //   if (value == null || value.isEmpty) {
                  //     return 'Harap Di isi!';
                  //   }
                  //   return null;
                  // },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: TextFormField(
                  keyboardType: TextInputType.phone,
                  controller: _telpController,
                  decoration: InputDecoration(
                    labelText: 'No Telepon',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'No Telepon Supplier',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _telpController.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, color: Colors.black),
                    ),
                  ),
                  // validator: (value) {
                  //   if (value == null || value.isEmpty) {
                  //     return 'Harap Di isi!';
                  //   }
                  //   return null;
                  // },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _updateData();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 50,
                    vertical: 16,
                  ),
                ),
                child: Text('Save', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

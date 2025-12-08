import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TambahSupplierScreen extends StatefulWidget {
  const TambahSupplierScreen({super.key});

  @override
  State<TambahSupplierScreen> createState() => _TambahsupplierScreenState();
}

class _TambahsupplierScreenState extends State<TambahSupplierScreen> {
final TextEditingController _namaController = TextEditingController();
final TextEditingController _alamatController = TextEditingController();
final TextEditingController _telpController = TextEditingController();
String? _selectedBrand;
 final _formKey = GlobalKey<FormState>();

 Future<bool> _cekDuplikat(String nama, String brandId, String alamat, String telp) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Supplier')
        .where('nama', isEqualTo: nama)
        .where('brandId', isEqualTo: brandId)
        .where('alamat', isEqualTo: alamat)
        .where('telp', isEqualTo: telp)
        .get();
    return snapshot.docs.isNotEmpty;
  }

 Future<void> _tambahSupplier() async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
   final now = DateTime.now();
  if (uid == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('User not found')),
    );
    return;
  }

  if (_formKey.currentState!.validate()) {
    final nama = _namaController.text.trim();
    final brand = _selectedBrand;
    final alamat =
    //  _alamatcontroller.text.trim();
    _alamatController.text.isEmpty ? '-' : _alamatController.text.trim();
    final telp = 
    // _telpcontroller.text.trim();
    _telpController.text.isEmpty ? '-' : _telpController.text.trim();

    if (await _cekDuplikat(nama, brand!, alamat, telp)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Supplier ini sudah ada')),
      );
      return;
    }
    await FirebaseFirestore.instance.collection('Supplier').add({
      'nama': nama,
      'brandId': brand,
      'alamat': alamat ,
      'telp': telp,
      'createdAt': now,
      'uid': uid,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Supplier Berhasil Ditambahkan')),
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
        title: const Text('Tambah Supplier'),
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
          }, 
          icon: Icon(Icons.arrow_back, color: Colors.black,
          ),
          ),
      ),
      body: SingleChildScrollView(
         padding : EdgeInsets.all(16),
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
                      onPressed: (){
                        _namaController.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),
                  ),
                   validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harap Di isi!';
                    }
                    return null;
                  },
                ),
              ),
              //SizedBox(height: 10,),
              Padding(
                padding: const EdgeInsets.all(5.0),
                child: StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance.collection('Brand').snapshots(),
                          builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return CircularProgressIndicator();
                    }
                
                    final docs = snapshot.data!.docs;
                
                    return DropdownButtonFormField2<String>(
                       isExpanded: true,
                       isDense: false,
                      decoration: InputDecoration(
                        labelText: "Brand", 
                        hintText: "Pilih Brand",
                        labelStyle: TextStyle(color: Colors.black),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: Colors.black),
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                         //contentPadding: EdgeInsets.only(left: 10, right: 10, top: 5, bottom: 5),
                        ),
                        // buttonStyleData: ButtonStyleData(
                        //   //width: 48,
                        //   padding: EdgeInsets.zero
                        // ),
                        
                      items: docs.map((doc) {
                        return DropdownMenuItem<String>(
                          value: doc.id,
                          child: Text(doc['nama']),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedBrand = value!;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                return 'Harap Di isi!';
                          }
                           return null;
                      },
                      dropdownStyleData: DropdownStyleData(
                
                        //padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          
                        ),
                      ),
                      menuItemStyleData: MenuItemStyleData(
                
                        padding: EdgeInsets.symmetric(horizontal: 8),
                      ),
                    );
                  },
                ),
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
                      onPressed: (){
                        _namaController.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),
                  ),
                   validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harap Di isi!';
                    }
                    return null;
                  },
                ),
              ),
               Padding(
                padding: const EdgeInsets.all(5.0),
                child: TextFormField(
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
                      onPressed: (){
                        _namaController.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),
                  ),
                   validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Harap Di isi!';
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: (){
                  _tambahSupplier();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                ),
                child: Text('Tambah', style: TextStyle(color: Colors.white),),
                )
           ],
      
          ),
          

        ),
      ),

    );
  }
}
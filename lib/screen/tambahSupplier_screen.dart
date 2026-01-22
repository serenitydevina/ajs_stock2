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
//String? _selectedBrand;
List<String> _selectedBrands = [];
List<String> _selectedBrandnama = [];
 final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

 String extractKey(String input) {
    return input.toLowerCase().replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
  }

 Future<bool> _cekDuplikat(String key) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Supplier')
        .where('key', isEqualTo: key)
        .get();
    return snapshot.docs.isNotEmpty;
  }

 Future<void> _tambahSupplier() async {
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

  try{

  final uid = FirebaseAuth.instance.currentUser?.uid;
   final now = DateTime.now();
  if (uid == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('User not found')),
    );
    return;
  }

  //if (_formKey.currentState!.validate()) {
    final nama = _namaController.text.trim();
    final key = extractKey(nama);
    //final brand = _selectedBrands;
    final alamat =
    //  _alamatcontroller.text.trim();
    _alamatController.text.isEmpty ? '-' : _alamatController.text.trim();
    final telp = 
    // _telpcontroller.text.trim();
    _telpController.text.isEmpty ? '-' : _telpController.text.trim();

    // if(_selectedBrands.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(content: Text('Minimal pilih 1 brand')),
    //   );
    //   return;
    // }
    
    if (await _cekDuplikat(key)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Supplier ini sudah ada')),
      );
      return;
    }
    
    await FirebaseFirestore.instance.collection('Supplier').add({
      'nama': nama,
      'key': key,
      'brandId': _selectedBrands,
      'brandNama': _selectedBrandnama,
      'alamat': alamat ,
      'telp': telp,
      'createdAt': now,
      'uid': uid,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Supplier Berhasil Ditambahkan')),
    );
    Navigator.pop(context);  
  //}
} catch (e){
  ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal menambah: $e'))
  );
} finally {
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
                          stream: FirebaseFirestore.instance.collection('Brand').where('isActive', isEqualTo: true).snapshots(),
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

                          ...docs.map((doc){
                            final brandId = doc.id;
                            final brandName = doc['nama'];

                            return CheckboxListTile(
                              title: Text(brandName),
                              value: _selectedBrands.contains(brandId),
                              onChanged: (isChecked ){
                                setState((){
                                  if(isChecked==true){
                                    _selectedBrands.add(brandId);
                                    _selectedBrandnama.add(brandName);
                                  }else{
                                    _selectedBrands.remove(brandId);
                                    _selectedBrandnama.remove(brandName);
                                  }
                                });
                              },
                            );
                          }).toList(),
                      ],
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
                        _alamatController.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),
                  ),
                  //  validator: (value) {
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
                      onPressed: (){
                        _telpController.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),
                  ),
                  //  validator: (value) {
                  //   if (value == null || value.isEmpty) {
                  //     return 'Harap Di isi!';
                  //   }
                  //   return null;
                  // },
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: (){
                  _isLoading? null : _tambahSupplier();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                ),
                child: _isLoading? const CircularProgressIndicator( color: Colors.white,) :
                Text('Tambah', style: TextStyle(color: Colors.white),),
                )
           ],
      
          ),
          

        ),
      ),

    );
  }
}
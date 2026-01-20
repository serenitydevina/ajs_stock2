import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TambahpelangganScreen extends StatefulWidget {
  const TambahpelangganScreen({super.key});

  @override
  State<TambahpelangganScreen> createState() => _TambahpelangganScreenState();
}

class _TambahpelangganScreenState extends State<TambahpelangganScreen> {
  final TextEditingController _namacontroller = TextEditingController();
  final TextEditingController _asalcontroller = TextEditingController();
  final TextEditingController _alamatcontroller = TextEditingController();
  final TextEditingController _telpcontroller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  Future<bool> _cekDuplikat(String nama, String asal, String alamat, String telp) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('Pelanggan')
        .where('nama', isEqualTo: nama)
        .where('asal', isEqualTo: asal)
        .where('alamat', isEqualTo: alamat)
        .where('telp', isEqualTo: telp)
        .get();
    return snapshot.docs.isNotEmpty;
  }

 Future<void> _tambahPelanggan() async {
  if(_isLoading) return;
  
  if(!_formKey.currentState!.validate()) return;
  setState(() {
    _isLoading = true;

  });
  try {
  final uid = FirebaseAuth.instance.currentUser?.uid;
   final now = DateTime.now();
  if (uid == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('User not found')),
    );
    return;
  }

  if (_formKey.currentState!.validate()) {
    final nama = _namacontroller.text.trim();
    final asal = _asalcontroller.text.trim();
    final alamat =
    //  _alamatcontroller.text.trim();
    _alamatcontroller.text.isEmpty ? '-' : _alamatcontroller.text.trim();
    final telp = 
    // _telpcontroller.text.trim();
    _telpcontroller.text.isEmpty ? '-' : _telpcontroller.text.trim();

    if (await _cekDuplikat(nama, asal, alamat, telp)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pelanggan sudah ada')),
      );
      return;
    }
    await FirebaseFirestore.instance.collection('Pelanggan').add({
      'nama': nama,
      'asal': asal,
      'alamat': alamat ,
      'telp': telp,
      'createdAt': now,
      'uid': uid,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pelanggan Berhasil Ditambahkan')),
    );
    //if(!mounted) return;
    Navigator.pop(context);  
    //Navigator.pop(context, true);
  } 

  } catch(e){
     ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal menambah: $e'))
     );
  } finally {
    if(mounted){
      setState(() {
        _isLoading = false;
      });
    }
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
        title: Text('Tambah Pelanggan', style: TextStyle(color: Colors.black),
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
                  controller: _namacontroller,
                  decoration: InputDecoration(
                    labelText: 'Nama Pelanggan',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Nama Usaha / Individu',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color : Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: (){
                        _namacontroller.clear();}, 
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
                padding: EdgeInsets.all(5.0),
                child: TextFormField(
                  controller: _asalcontroller,
                  decoration: InputDecoration(
                    labelText: 'Asal',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Nama Kota',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color : Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: (){
                        _asalcontroller.clear();}, 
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
                padding: EdgeInsets.all(5.0),
                child: TextFormField(
                  controller: _alamatcontroller,
                  decoration: InputDecoration(
                    labelText: 'Alamat',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Lokasi Tempat Pelanggan',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color : Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: (){
                        _alamatcontroller.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(5.0),
                child: TextFormField(
                  controller: _telpcontroller,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Nomor Telepon',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Nomor Telepon Pelanggan',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color : Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: (){
                        _telpcontroller.clear();}, 
                      icon: Icon(Icons.cancel_outlined, 
                        color: Colors.black),
                      ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isLoading?null : _tambahPelanggan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(50),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 16),
                ),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white,) :
                Text('Tambah', style: TextStyle(color: Colors.white),),
                )
            ],
          ),
        ),
      ),
    );
  }
}
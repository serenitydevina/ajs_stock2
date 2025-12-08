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
  String? _selectedBrand;

  @override 
  void initState() {
    super.initState();
    _loadData();
    // _namaController.text = widget.supplier.nama;
    // _alamatController.text = widget.supplier.alamat;
    // _telpController.text = widget.supplier.telp;
    // _selectedBrand = widget.supplier.brandId;
  }

  Future<void> _loadData() async{
    final doc = await FirebaseFirestore.instance
    .collection('Supplier')
    .doc(widget.supplier.id)
    .get();

    final data = doc.data();
    if(data != null){
      _namaController.text = data['nama'] ?? '';
      _alamatController.text = data['alamat'] ?? '';
      _telpController.text = data['telp'] ?? '';
      _selectedBrand = data['brandId'] ?? '';
    }
  }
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

  Future<void> _updateData() async {
    final newNama = _namaController.text.trim();
    final newBrand = _selectedBrand;
    final newAlamat = _alamatController.text.trim();
    final newTelp = _telpController.text.trim();

    if (_formKey.currentState!.validate()) {
      final nama = _namaController.text.trim();
      final brand = _selectedBrand;
      final alamat = _alamatController.text.trim();
      final telp = _telpController.text.trim();

      if (await _cekDuplikat(nama, _selectedBrand!, alamat, telp)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Supplier ini sudah ada')),
        );
        return;
      }

      await FirebaseFirestore.instance
          .collection('Supplier')
          .doc(widget.supplier.id)
          .update({
        'nama': newNama,
        'brandId':newBrand,
        'alamat': newAlamat,
        'telp': newTelp,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data Supplier berhasil diperbarui"))
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Edit Supplier', style: TextStyle(color: Colors.black),),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        leading: IconButton(onPressed: () {Navigator.pop(context);}, icon: Icon(Icons.arrow_back, color: Colors.black,)), 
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
                      value: _selectedBrand,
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
                  _updateData();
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
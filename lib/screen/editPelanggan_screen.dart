import 'package:ajs_stock2/model/pelanggan.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditPelangganScreen extends StatefulWidget {
  final Pelanggan pelanggan;
  const EditPelangganScreen({super.key, required this.pelanggan});

  @override
  State<EditPelangganScreen> createState() => _EditpelangganScreenState();
}

class _EditpelangganScreenState extends State<EditPelangganScreen> {
  final TextEditingController _namacontroller = TextEditingController();
  final TextEditingController _asalcontroller = TextEditingController();
  final TextEditingController _alamatcontroller = TextEditingController();
  final TextEditingController _telpcontroller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadData();
    // _namacontroller.text = widget.pelanggan.nama;
    // _asalcontroller.text = widget.pelanggan.asal;
    // _alamatcontroller.text = widget.pelanggan.alamat;
    // _telpcontroller.text = widget.pelanggan.telp;
  }

  Future<void> _loadData() async {
    final doc =
        await FirebaseFirestore.instance
            .collection('Pelanggan')
            .doc(widget.pelanggan.id)
            .get();

    final data = doc.data();
    if (data != null) {
      _namacontroller.text = data['nama'] ?? '';
      _asalcontroller.text = data['asal'] ?? '';
      _alamatcontroller.text = data['alamat'] ?? '';
      _telpcontroller.text = data['telp'] ?? '';
    }
  }

  Future<bool> _cekDuplikat(
    String nama,
    String asal,
    String alamat,
    String telp,
  ) async {
    final snapshot =
        await FirebaseFirestore.instance
            .collection('Pelanggan')
            .where('nama', isEqualTo: nama)
            .where('asal', isEqualTo: asal)
            .where('alamat', isEqualTo: alamat)
            .where('telp', isEqualTo: telp)
            .get();
    // return snapshot.docs.isNotEmpty;
    for (var doc in snapshot.docs) {
      if (doc.id != widget.pelanggan.id) {
        return true;
      }
    }
    return false;
  }

  Future<void> _updateData() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newNama = _namacontroller.text.trim();
    final newAsal = _asalcontroller.text.trim();
    final newAlamat = _alamatcontroller.text.trim();
    final newTelp = _telpcontroller.text.trim();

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
    Navigator.pop(context);

      await FirebaseFirestore.instance
          .collection('Pelanggan')
          .doc(widget.pelanggan.id)
          .update({
            'nama': newNama,
            'asal': newAsal,
            'alamat': _alamatcontroller.text.isEmpty ? '-' : newAlamat,
            'telp': _telpcontroller.text.isEmpty ? '-' : newTelp,
          });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Data Pelanggan berhasil diperbarui")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text("Edit Pelanggan"),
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
                  controller: _namacontroller,
                  decoration: InputDecoration(
                    labelText: 'Nama Pelanggan',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Nama Usaha / Individu',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _namacontroller.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, color: Colors.black),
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
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _asalcontroller.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, color: Colors.black),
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
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _alamatcontroller.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, color: Colors.black),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(5.0),
                child: TextFormField(
                  keyboardType: TextInputType.phone,
                  controller: _telpcontroller,
                  decoration: InputDecoration(
                    labelText: 'Nomor Telepon',
                    labelStyle: TextStyle(color: Colors.black),
                    hintText: 'Nomor Telepon Perusahaan',
                    hintStyle: TextStyle(color: Colors.black),
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      onPressed: () {
                        _telpcontroller.clear();
                      },
                      icon: Icon(Icons.cancel_outlined, color: Colors.black),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _updateData,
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

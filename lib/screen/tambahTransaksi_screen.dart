import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:rxdart/rxdart.dart';

class TambahtransaksiScreen extends StatefulWidget {
  const TambahtransaksiScreen({super.key});

  @override
  State<TambahtransaksiScreen> createState() => _TambahtransaksiScreenState();
}

class _TambahtransaksiScreenState extends State<TambahtransaksiScreen> {
  final TextEditingController _searchPeopleController = TextEditingController();
final TextEditingController _searchBarangController = TextEditingController();

List<Map<String, dynamic>> filteredPeople = [];
List<Map<String, dynamic>> filteredBarang = [];

bool showPeopleList = false;
bool showBarangList = false;

  String? selectedBarang;
  String? selectedPeople;
  final TextEditingController _dateController = TextEditingController();
  int jenis = 1; // 1 = masuk, 2 = keluar
  final TextEditingController _jumlahController = TextEditingController();

  Stream<List<Map<String, dynamic>>> getAllCustomers() {
    final pelanggan = FirebaseFirestore.instance.collection("Pelanggan").snapshots();
    final supplier = FirebaseFirestore.instance.collection("Supplier").snapshots();
    return Rx.combineLatest2(pelanggan, supplier,
        (QuerySnapshot p, QuerySnapshot s) {
      final pl = p.docs.map((d) => {
            "id": d.id,
            "nama": d['nama'],
            "tipe": "pelanggan",
          });

      final sp = s.docs.map((d) => {
            "id": d.id,
            "nama": d['nama'],
            "tipe": "supplier",
          });
      return [...pl, ...sp].toList();
    });
  }

  Future<void> _pilihTanggal() async {
    DateTime? _picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (_picked != null) {
      setState(() {
        _dateController.text = _picked.toString().split(" ")[0];
      });
    }
  }

  void tambahTransaksi() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User not found')),
      );
      return;
    }
    if (selectedBarang == null ||
        selectedPeople == null ||
        _dateController.text.isEmpty ||
        _jumlahController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi')),
      );
      return;
    }

    final jumlah = int.tryParse(_jumlahController.text.trim());
    if (jumlah == null || jumlah <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Jumlah harus angka positif')),
      );
      return;
    }

    final now = DateTime.now();
    await FirebaseFirestore.instance.collection("Transaksi").add({
      'barang': selectedBarang,
      'nama': selectedPeople,
      'tanggal': _dateController.text,
      'jumlah': jumlah,
      'jenis': jenis,
      'created_at': now,
      'userId': uid,
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Transaksi berhasil ditambahkan')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Tambah Transaksi', style: TextStyle(color: Colors.black)),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back, color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Dropdown untuk Pelanggan/Supplier
              StreamBuilder<List<Map<String, dynamic>>>(
  stream: getAllCustomers(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return CircularProgressIndicator();
    }

    final data = snapshot.data!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchPeopleController,
          decoration: InputDecoration(
            labelText: "Cari Pelanggan / Supplier",
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() {
              showPeopleList = true;
              filteredPeople = data
                  .where((e) =>
                      e['nama']
                          .toLowerCase()
                          .contains(value.toLowerCase()))
                  .toList();
            });
          },
        ),

        if (showPeopleList)
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
            ),
            child: ListView.builder(
              itemCount: filteredPeople.length,
              itemBuilder: (context, index) {
                final item = filteredPeople[index];
                return ListTile(
                  title: Text(item['nama']),
                  subtitle: Text(item['tipe']),
                  onTap: () {
                    setState(() {
                      selectedPeople = item['nama'];
                      _searchPeopleController.text = item['nama'];
                      showPeopleList = false;
                    });
                  },
                );
              },
            ),
          ),
      ],
    );
  },
),

              SizedBox(height: 16),
              // Dropdown untuk Barang
              StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance.collection('Barang').snapshots(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return CircularProgressIndicator();
    }

    final barangList = snapshot.data!.docs.map((doc) {
      return {
        'id': doc.id,
        'nama': doc['nama'],
      };
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchBarangController,
          decoration: InputDecoration(
            labelText: "Cari Barang",
            border: OutlineInputBorder(),
          ),
          onChanged: (value) {
            setState(() {
              showBarangList = true;
              filteredBarang = barangList
                  .where((e) =>
                      e['nama']
                          .toLowerCase()
                          .contains(value.toLowerCase()))
                  .toList();
            });
          },
        ),

        if (showBarangList)
          Container(
            height: 200,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
            ),
            child: ListView.builder(
              itemCount: filteredBarang.length,
              itemBuilder: (context, index) {
                final item = filteredBarang[index];
                return ListTile(
                  title: Text(item['nama']),
                  onTap: () {
                    setState(() {
                      selectedBarang = item['nama'];
                      _searchBarangController.text = item['nama'];
                      showBarangList = false;
                    });
                  },
                );
              },
            ),
          ),
      ],
    );
  },
),

              SizedBox(height: 16),
              // TextField untuk Tanggal
              TextField(
                controller: _dateController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Tanggal',
                  border: OutlineInputBorder(),
                ),
                onTap: _pilihTanggal,
              ),
              SizedBox(height: 16),
              // TextField untuk Jumlah
              TextField(
                controller: _jumlahController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              // Radio untuk Jenis
              Row(
                children: [
                  Radio<int>(
                    value: 1,
                    groupValue: jenis,
                    onChanged: (value) => setState(() => jenis = value!),
                  ),
                  Text('Masuk'),
                  SizedBox(width: 16),
                  Radio<int>(
                    value: 2,
                    groupValue: jenis,
                    onChanged: (value) => setState(() => jenis = value!),
                  ),
                  Text('Keluar'),
                ],
              ),
              SizedBox(height: 16),
              // Tombol Submit
              ElevatedButton(
                onPressed: tambahTransaksi,
                child: Text('Tambah Transaksi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'dart:convert';
import 'package:ajs_stock2/model/Users.dart';
import 'package:ajs_stock2/screen/full_image_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageAkunScreen extends StatefulWidget {
  const ManageAkunScreen({super.key});

  @override
  State<ManageAkunScreen> createState() => _ManageakunScreenState();
}

class _ManageakunScreenState extends State<ManageAkunScreen>  {
    List<String> role = ['staffGudang', 'admin','pimpinan'];
  //late AnimationController _controller;
    Map<String, String> selectedRoles = {};
    
  @override
  void initState() {
    super.initState();
    // _controller = AnimationController(vsync: this);
  }


  @override
  void dispose() {
    //_controller.dispose();
    super.dispose();
  }

  Widget _buildImage(String base64) {
  try {
    return Image.memory(
      base64Decode(base64),
      width: 80,
      height: 80,
      fit: BoxFit.cover,
    );
  } catch (e) {
    return Image.asset(
      'assets/logo CV AJS.jpg',
      width: 80,
      height: 80,
      fit: BoxFit.cover,
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: const Text('Atur Akun Pekerja', style: TextStyle(color: Colors.black),),
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
            },
          icon: Icon(Icons.arrow_back, color: Colors.black,),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance.collection('Users').snapshots(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return const Center(child: CircularProgressIndicator());
    }

    final userList = snapshot.data!.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Users(
        id: doc.id,
        userName: data['userName'] ?? '',
        email: data['email'] ?? '',
        role: data['role'] ?? 'staffGudang',
        gambarUrl: data['gambarUrl'] ?? '',
      );
    }).toList();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            itemCount: userList.length,
            itemBuilder: (context, index) {
              final user = userList[index];
              final currentRole =
                  selectedRoles[user.id] ?? user.role;

              return Card(
                margin: const EdgeInsets.all(8),
                color: const Color.fromRGBO(193, 18, 31, 1.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      GestureDetector(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: user.gambarUrl.isNotEmpty
                              ? 
                              // Image.memory(
                              //     base64Decode(user.gambarUrl),
                              //     width: 80,
                              //     height: 80,
                              //     fit: BoxFit.cover,
                              //   )
                              _buildImage(user.gambarUrl)
                              : Image.asset(
                                  'assets/logo CV AJS.jpg',
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                ),
                                
                        ),
                        onTap: (){
                          if(user.gambarUrl.isEmpty) return;
                  Navigator.push(context, MaterialPageRoute(builder: (context){
                    return FullImageScreen(imageBase64: user.gambarUrl
                    );
                  },
                  ),
                  );
                },
                      ),
                      
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                user.userName,
                                //maxLines: 1,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  overflow: TextOverflow.ellipsis
                                ),
                              ),
                            ),
                            Text(
                              user.email,
                              maxLines: 1,
                              style: const TextStyle(
                                  color: Colors.white, overflow: TextOverflow.ellipsis),
                            ),
                            const SizedBox(height: 8),
                            DropdownButton<String>(
                             //style: TextStyle(color: Colors.white),
                              //dropdownColor: Colors.white,
                              isExpanded: true,
                              iconEnabledColor: Colors.white,
                              value: role.contains(currentRole)
                                  ? currentRole
                                  : role.first,
                              items: role.map((value) {
                                return DropdownMenuItem(
                                  value: value,
                                  child: 
                                  // Text(value),
                                  Text(
                                    value == 'staffGudang'
                                        ? 'Staff Gudang'
                                        : value == 'admin'
                                            ? 'Admin'
                                            : value == 'pimpinan'
                                            ? 'Pimpinan'
                                            : '',
                                   // style: const TextStyle(color: Colors.white),
                                  ),
                            
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedRoles[user.id] = value!;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        
      ],
    );
  },
),
      bottomNavigationBar: Padding(
          //padding: EdgeInsets.only(bottom: 150, left: 20, right: 20),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: ElevatedButton.icon(
            onPressed: () async {
              final batch =
                  FirebaseFirestore.instance.batch();
          
              selectedRoles.forEach((userId, role) {
                batch.update(
                  FirebaseFirestore.instance
                      .collection('Users')
                      .doc(userId),
                      {'role': role},
                );
              });
              //print('SELECTED ROLES: $selectedRoles');

              await batch.commit();
              if(!mounted) return;
          
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Role berhasil diperbarui'),
                ),
              );
              Navigator.pop(context);
            },
            icon: Icon(Icons.check, color: Colors.white,),
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  const Color.fromRGBO(193, 18, 31, 1.0),
              padding:
                  const EdgeInsets.symmetric(vertical: 4, horizontal: 22),
            ),
            label: Text('Simpan', style: TextStyle(color: Colors.white),),
            // child: const Text(
            //   'Simpan ',
            //   style: TextStyle(fontSize: 16, color: Colors.white),
            // ),
          ),
        ),

    );
  }
}
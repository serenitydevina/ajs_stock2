import 'package:flutter/material.dart';

class ManageAkunScreen extends StatefulWidget {
  const ManageAkunScreen({super.key});

  @override
  State<ManageAkunScreen> createState() => _ManageakunScreenState();
}

class _ManageakunScreenState extends State<ManageAkunScreen>  {
  //late AnimationController _controller;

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
      body: SingleChildScrollView(
        
      ),
    );
  }
}
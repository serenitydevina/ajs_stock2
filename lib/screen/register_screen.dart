import 'dart:convert';
import 'dart:io';

import 'package:ajs_stock2/screen/login_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  File? _image;
  String? _base64Image;
  final ImagePicker _picker = ImagePicker();
  bool _isUploading = false;

  @override
  void initState(){
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showInfoDialog());

  }

  void _showInfoDialog(){
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => GestureDetector(
        onTap: () => Navigator.pop(context),
        child: AlertDialog(
          title: Text('Informasi', textAlign: TextAlign.center,),
          titleTextStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Righteous', fontSize: 30, ),
          content: SingleChildScrollView(
            child: Text("Gambar profil perusahaan di halaman ini \n"
            "adalah tempat pengisian foto profil akun anda. Anda hanya perlu klik gambar tersebut dan memilih camera atau galeri untuk mengunggah gambar profil. \n"
            "Namun, anda tidak wajib isi foto profil di halaman ini, anda masih bisa pilih foto profil di halaman edit profil akun.",
            textAlign: TextAlign.justify, style: TextStyle(color: Colors.white),
            ),
          ),
          backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if(pickedFile !=null){
      setState((){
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
    setState(() {
      _base64Image = base64Encode(compressedImage);
    });
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context, 
      builder: (context) =>AlertDialog(
        backgroundColor:  Color.fromRGBO(193, 18, 31, 1.0),
        title: Text('Choose Image Source', style: TextStyle(color: Colors.white),
        ),
        actions : [
          TextButton(
            onPressed: (){
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            } ,
            child: Text('Camera',style: TextStyle(color: Colors.white),
            ),
          ),
          TextButton(
            onPressed: (){
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
            child: Text('Gallery',style: TextStyle(color: Colors.white),
            ),
          ),
        ],
        
      ), 
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: Color.fromRGBO(253, 240, 213, 1.0),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              //_image !=null ? Image.file(_image!, height: 200, width: 200, fit: BoxFit.cover,) 
              GestureDetector(
                  onTap: _showImageSourceDialog,
                  child: _image == null
                  ? Image.asset('assets/logo CV AJS.jpg', height: 200, width: 200)
                  : Image.file(_image!, height: 200, width: 200, fit: BoxFit.cover),
                  ),
              const SizedBox(height: 16),
              const Text(
                "Register",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Righteous',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Padding(padding: const EdgeInsets.all(5.0),
                        child: TextFormField(
                          controller: _namaController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                               borderSide: BorderSide(color: Colors.black),
                            ),
                            labelText: 'Username',
                            labelStyle: TextStyle(color: Colors.black),
                            hintText: 'Buat username akun anda',
                             hintStyle: TextStyle(color: Colors.black),
                             focusedBorder: OutlineInputBorder(
                               borderSide: BorderSide(color: Colors.black),
                             ),

                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _namaController.clear();
                                });
                              }, 
                            icon: 
                            const Icon(Icons.cancel_outlined),
                            color: Colors.black,
                            ), 
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Silahkan Masukkan Nama anda';
                            }
                            return null;
                          },
                      ),
                      ),
                      Padding(padding: const EdgeInsets.all(5.0),
                        child: TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                               borderSide: BorderSide(color: Colors.black),
                            ),
                            labelText: 'Email',
                            labelStyle: TextStyle(color: Colors.black),
                            hintText: 'Masukkan email untuk login akun anda',
                             hintStyle: TextStyle(color: Colors.black),
                             focusedBorder: OutlineInputBorder(
                               borderSide: BorderSide(color: Colors.black),
                             ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _emailController.clear();
                                });
                              }, 
                            icon: 
                            const Icon(Icons.cancel_outlined),
                            color: Colors.black,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty ) {
                              return 'Silahkan Masukkan Email anda';
                            }
                            return null;
                          },
                      ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(5.0),
                        child: TextFormField(
                          controller: _passwordController,
                         obscureText: !_isPasswordVisible,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                             borderSide: BorderSide(color: Colors.black),
                            ),
                            labelText: 'Password',
                            labelStyle: TextStyle(color: Colors.black),
                            hintText: 'Buat password akun anda',
                            hintStyle: TextStyle(color: Colors.black),
                            suffixIcon: IconButton(
                              icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                              onPressed: () {
                                setState(() {
                                  _isPasswordVisible = !_isPasswordVisible;
                                });
                              },
                              color: Colors.black,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.black),
                            )
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty ) {
                              return 'Silahkan Masukkan Password anda';
                            }if(value.length < 6) {
                              return 'Password minimal 6 karakter';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: RichText(
                              text: TextSpan(
                                text: 'Sudah punya akun? ',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: 'Righteous',
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Login',
                                    style: const TextStyle(
                                      fontFamily: 'Righteous',
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,    
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                       Navigator.of(context).pushReplacement(MaterialPageRoute(builder :(context) => LoginScreen(),
                                       ),
                                       );
                                      },
                                  ),
                                ],
                              ),
                              ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                
                children: [
                  ElevatedButton(
                    onPressed: _isLoading?null:_register,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),

                      ),
                     fixedSize: Size(225, 40),
                    ),
                    child: _isLoading?const CircularProgressIndicator(color: Colors.white,) :
                    Text('Register', style: TextStyle(
                      fontFamily: 'Righteous',
                      color: Colors.white, ),
                    ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

  }
  void _register() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() => _isLoading = true);
    try{
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);

    await FirebaseFirestore.instance.collection('Users').doc(userCredential.user!.uid).set({ 
      'gambarUrl': _base64Image ?? '',
      'userName': _namaController.text.trim(),
      'email': email,
      'role': 'staffGudang'
    });
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginScreen()));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Akun berhasil dibuat')));

    //Navigator.pushReplacementNamed(context, role == 'admin' ? '/admin' : '/user');
    }on FirebaseAuthException catch(error){
      _showErrorMessage(_getAuthErrorMessage(error.code));
    }catch(error){
      _showErrorMessage('An error occurred: $error',);
      
    }finally{
      setState(() => _isLoading = false);
    }
  }
  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _isValidEmail(String email) {
    String emailRegex =
        r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(?:\.[a-zAZ0-9-]+)*$";
    return RegExp(emailRegex).hasMatch(email);
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return ' Password lemah';
      case 'email-already-in-use':
        return 'Email sudah terdaftar, silahkan gunakan email lain';
      case 'invalid-email':
        return 'Format Email tidak valid. Pastikan berformat nama@domain.ext, contoh: ajs@gmail.com';
      default:
        return 'Terjadi kesalahan, silahkan coba lagi';
    }
  }
   @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  }

import 'package:ajs_stock2/screen/register_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isPasswordVisible = false;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: Color.fromRGBO(253, 240, 213, 1.0),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 50),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/logo CV AJS.jpg',
                  width: 200,
                  height: 200,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                "Login",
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
                          controller: _emailController,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                               borderSide: BorderSide(color: Colors.black),
                            ),
                            labelText: 'Email',
                            labelStyle: TextStyle(color: Colors.black),
                            hintText: 'Masukkan Email Anda',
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
                            if (value == null || value.isEmpty) {
                              return 'Email tidak boleh kosong';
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
                            hintText: 'Masukkan Password Anda',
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
                            if (value == null || value.isEmpty) {
                              return 'Password tidak boleh kosong';
                            } else if (value.length < 6) {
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
                                text: 'Belum punya akun? ',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontFamily: 'Righteous',
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Register',
                                    style: const TextStyle(
                                      fontFamily: 'Righteous',
                                      color: Colors.blue,
                                      decoration: TextDecoration.underline,    
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                       Navigator.of(context).pushReplacement(MaterialPageRoute(builder :(context) => RegisterScreen(),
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
                    onPressed: _isLoading?null:_login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),

                      ),
                     fixedSize: Size(225, 40),
                    ),
                    child: _isLoading ? CircularProgressIndicator(color: Colors.white,) :
                    Text('Login', style: TextStyle(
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
  // void _login() async{
  //   if (!_formKey.currentState!.validate()) {
  //     return;

      
  //   }
  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;
  //   setState(() => _isLoading = true);
  //   if(!mounted) return;
  //   try{
  //     final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(email: _emailController.text, password: _passwordController.text);
  //     final doc = await FirebaseFirestore.instance.collection('Users').doc(userCredential.user!.uid).get();
  //     final role = doc['role'];
  //     if(role == 'pimpinan'){
  //      Navigator.pushReplacementNamed(context, '/pimpinan');
  //     }else if(role == 'admin'){
  //       Navigator.pushReplacementNamed(context, '/admin');
  //     }else{
  //       Navigator.pushReplacementNamed(context, '/staffGudang');
  //     }
  //     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login Berhasil')));
  //   }on FirebaseAuthException catch (error) {
  //     _showSnackBar(_getAuthErrorMessage(error.code));
  //   } catch (error) {
  //     _showSnackBar('An error occurred: $error');
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }

  void _login() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isLoading = true);
  

  try {
    final userCredential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    final uid = userCredential.user!.uid;

    final doc = await FirebaseFirestore.instance
        .collection('Users')
        .doc(uid)
        .get();

    if (!doc.exists) {
      await FirebaseAuth.instance.signOut();
      _showSnackBar('Data user tidak ditemukan');
      return;
    }

    final role = doc.data()?['role'];

    if (!mounted) return;

    if (role == 'pimpinan') {
      Navigator.pushReplacementNamed(context, '/pimpinan');
    } else if (role == 'admin') {
      Navigator.pushReplacementNamed(context, '/admin');
    } else if (role == 'staffGudang') {
      Navigator.pushReplacementNamed(context, '/staff');
    } else {
      _showSnackBar('Role tidak valid');
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login Berhasil')));

  } on FirebaseAuthException catch (e) {
    _showSnackBar(_getAuthErrorMessage(e.code));
  } on FirebaseException catch (e) {
    _showSnackBar('Firestore error: ${e.code}');
  } catch (e) {
    _showSnackBar('Error: $e');
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}

    void _showSnackBar(String message) {
      if(!mounted) return;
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
      case 'user-not-found':
        return 'No user found with that email';
      // case 'wrong-password':
      //   return 'Wrong password. Please try again.';
      case 'invalid-email':
        return 'Format Email anda tidak valid. Pastikan berformat nama@domain.ext, contoh: ajs@gmail.com';
      case 'invalid-credential':
        return 'Email atau password salah';
      default:
        return 'An error occurred. Please try again.';
    }
  }
}
import 'package:ajs_stock2/firebase_options.dart';
import 'package:ajs_stock2/screen/home_screen.dart';
import 'package:ajs_stock2/screen/login_screen.dart';
import 'package:ajs_stock2/screen/profile_screen.dart';
import 'package:ajs_stock2/screen/register_screen.dart';
import 'package:ajs_stock2/screen/product_screen.dart';
import 'package:ajs_stock2/screen/tambahBrand_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:ajs_stock2/screen/splash_screen.dart';
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MainApp());
  await FirebaseMessaging.instance.requestPermission();
}

Future<void> tokenFCM() async{
String? token = await FirebaseMessaging.instance.getToken();
print('FCM Token: $token');
}

@override

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AJS STOCK',
      theme: ThemeData(
        fontFamily: 'Righteous', 
        scaffoldBackgroundColor: Color.fromRGBO(253, 240, 213, 1.0),
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        //colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SplashScreen(),
      initialRoute: '/',
      routes: {
        '/splash': (context) => SplashScreen(),
        '/login': (context) => LoginScreen(),
        '/register': (context) => RegisterScreen(),
        '/staffGudang': (context) => MainScreen(role: 'Staff Gudang',),
        '/admin': (context) => MainScreen(role: 'admin',),
        '/pimpinan': (context) => MainScreen(role: 'pimpinan',),
      }
    );
  }
}

class MainScreen extends StatefulWidget {
  final String role;
  const MainScreen({super.key, required this.role,});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".



  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(role: widget.role),
      ProdukScreen(role: widget.role,),
      ProfileScreen(role: widget.role,),
    ];
    tokenFCM();
  }
  
  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
     body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: [
          _buildBottomNavigationBarItem(
            icon: Icons.home, 
            label: 'Home', 
            isSelected: _currentIndex == 0,
            context: context,
            ),
          _buildBottomNavigationBarItem(
            icon: Icons.warehouse, 
            label: 'Produk', 
            isSelected: _currentIndex == 1,
            context: context,
            ),
          _buildBottomNavigationBarItem(
            icon: Icons.person, 
            label: 'Profile', 
            isSelected: _currentIndex == 2,
            context: context,
            ),
        ],
        backgroundColor: Color.fromRGBO(193, 18, 31, 1.0) ,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white,
      ),
      floatingActionButton: 
      widget.role == 'pimpinan' && _currentIndex == 0
      ? FloatingActionButton(
        onPressed: (){
          Navigator.of(context). push(MaterialPageRoute(builder: (context) => TambahbrandScreen()));
        }, 
        backgroundColor: Color.fromRGBO(193, 18, 31, 1.0),
        child: Icon(Icons.add),
        foregroundColor: Colors.white,
        shape: CircleBorder(),
        ) 
        : null
    );
    
  }
  BottomNavigationBarItem _buildBottomNavigationBarItem({
    required IconData icon,
    required String label,
    required bool isSelected ,
    required BuildContext context,
  }) {
    return BottomNavigationBarItem(
     icon: Stack(
      alignment: Alignment.center,
      children: [
        if(isSelected)
        Container(
          width: 64,
          height: 32,
          decoration: BoxDecoration(
            //shape: BoxShape.rectangle,
            borderRadius: BorderRadius.circular(16),
            color: Color.fromRGBO(0, 48, 73, 1.0),
          ),
        ),
        Icon(icon),
      ]
     ),
     label: label,
    );
  }
}
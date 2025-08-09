import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:sahatii/screens/buyer_screen.dart';
import 'package:sahatii/screens/loginscreen.dart';
import 'package:sahatii/screens/seller_screen.dart';
import 'package:sahatii/screens/signup_screen.dart';
import 'package:sahatii/screens/splash.dart';
import 'package:sahatii/screens/welcome_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  if (kIsWeb) {
    await FirebaseAppCheck.instance.activate(
      webProvider: ReCaptchaV3Provider('YOUR_RECAPTCHA_KEY'),
    );
  } else {
    await FirebaseAppCheck.instance.activate();
  }
//test
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const AuthWrapper(), // Use AuthWrapper for routing
      routes: {
        '/signup': (context) => const SignUp(),
        '/login': (context) => const Login(x: 0, data: null, fromWhere: 0),
        '/buyer': (context) => const BuyerScreen(),
        '/seller': (context) => const SellerScreen(),
        '/welcome': (context) => const WelcomeScreen(),
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  // ignore: use_super_parameters
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.active) {
          final User? user = snapshot.data;

          // If user is logged in, navigate to welcome screen (or home screen)
          if (user != null) {
            return const WelcomeScreen(); // Change this to your home screen if necessary
          } else {
            // If user is not logged in, navigate to the login screen
            return const Login(
              x: 0,
              data: null,
              fromWhere: 0,
            ); // This can be your login screen
          }
        }
        // While waiting for connection, show a loading indicator
        return const SplashScreen(); // Show your splash screen while loading
      },
    );
  }
}

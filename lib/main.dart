// This imports all the standard Material Design widgets
import 'package:flutter/material.dart';

// 1. Import the Firebase core package
import 'package:firebase_core/firebase_core.dart';
// 2. Import the auto-generated Firebase options file
import 'firebase_options.dart';
// 3. Import the native splash package
import 'package:flutter_native_splash/flutter_native_splash.dart';
// 4. Import Provider
import 'package:provider/provider.dart';
// 5. Import AuthWrapper
import 'screens/Auth_wrapper.dart';
// 6. Import CartProvider
import 'providers/cart_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  // 1. Make the 'main' function asynchronous
  // 2. Ensure Flutter is ready before calling native code
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // 3. Preserve the splash screen (only for mobile platforms)
  try {
    FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  } catch (e) {
    // Ignore error on web platform
    print('Splash screen not available on this platform: $e');
  }

  // 4. Initialize Firebase
  await Firebase.initializeApp(
    // 5. Use the options from our generated file
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Set persistence (web-safe; no-op on mobile if unsupported)
  try {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  } catch (e) {
    // ignore if not supported
    print('Auth persistence set error/ignored: $e');
  }

  // Create provider instance and initialize listener BEFORE runApp
  final cartProvider = CartProvider();
  cartProvider.initializeAuthListener();

  // Run the app with the existing provider instance
  runApp(
    ChangeNotifierProvider.value(
      value: cartProvider,
      child: const MyApp(),
    ),
  );

  // 7. Remove the splash screen after app is ready (only for mobile platforms)
  try {
    FlutterNativeSplash.remove();
  } catch (e) {
    // Ignore error on web platform
    print('Could not remove splash screen: $e');
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. MaterialApp is the root of your app
    return MaterialApp(
      // 2. This removes the "Debug" banner
      debugShowCheckedModeBanner: false,
      title: 'eCommerce App',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      // 3. Set AuthWrapper as the home
      home: const AuthWrapper(),
    );
  }
}





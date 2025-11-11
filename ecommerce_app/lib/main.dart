// This imports all the standard Material Design widgets
import 'package:flutter/material.dart';

// 1. Import the Firebase core package
import 'package:firebase_core/firebase_core.dart';
// 2. Import the auto-generated Firebase options file
import 'firebase_options.dart';
// 3. Import the native splash package
import 'package:flutter_native_splash/flutter_native_splash.dart';
// 4. Import AuthWrapper
import 'screens/auth_wrapper.dart';

void main() async {
  // 1. Make the 'main' function asynchronous
  // 2. Ensure Flutter is ready before calling native code
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  
  // 3. Preserve the splash screen
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // 4. Initialize Firebase
  await Firebase.initializeApp(
    // 5. Use the options from our generated file
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 6. Run the app
  runApp(const MyApp());

  // 7. Remove the splash screen after app is ready
  FlutterNativeSplash.remove();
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

}


}


}


}


}


import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// your existing screens
import 'package:find_ruhi/Home/Homepage.dart';
import 'package:find_ruhi/Splash/splash.dart';
import 'package:find_ruhi/reportScreen/reportScreen.dart';
import 'login_register.dart';
import 'Admin/adminScreen.dart';

// firestore-based pages
import 'next/inbox_page_firestore_next.dart';
import 'next/notifications_page_next.dart';
import 'next/chat_screen_firebase.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

/// Logged-in ইউজারের UID থেকে deterministic alias বানাই
/// যাতে UI-তে real identity না দেখায় (user1/user2/user3)
String _aliasForCurrentUser() {
  final u = FirebaseAuth.instance.currentUser;
  if (u == null) return 'user2';
  final sum = u.uid.codeUnits.fold<int>(0, (a, b) => a + b);
  final idx = sum % 3;
  return idx == 0 ? 'user1' : (idx == 1 ? 'user2' : 'user3');
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.purple,
        useMaterial3: true,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: SplashScreen(),

      // Static routes
      routes: {
        '/inbox': (_) =>
            InboxPageFirestoreNext(currentAlias: _aliasForCurrentUser()),
        '/notifications': (_) => const NotificationsPageNext(),
      },

      // Routes with arguments
      onGenerateRoute: (settings) {
        if (settings.name == '/chat') {
          // expect: {'chatId':..., 'name':..., 'imageUrl':...}
          final args = settings.arguments as Map<String, dynamic>;
          return MaterialPageRoute(
            builder: (_) => ChatScreenFirebase(
              chatId: args['chatId'] as String,
              name: args['name'] as String,
              imageUrl: (args['imageUrl'] as String?) ?? '',
              currentAlias: _aliasForCurrentUser(),
            ),
          );
        }
        return null;
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Splash while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Logged in
        if (snapshot.hasData) {
          final user = snapshot.data!;
          // Admin shortcut (your original logic)
          if (user.email == "maria@gmail.com") {
            return AdminDashboardScreen();
          }
          return const Homepage();
        }

        // Not logged in
        return const LoginRegisterPage();
      },
    );
  }
}
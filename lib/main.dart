import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'services/cart_service.dart';
import 'services/favorites_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
        // The cart and the favorites follow the Firebase auth state:
        // each service binds to the signed-in user's Firestore data and
        // detaches on sign-out (their persisted copies stay in Firestore
        // for the next sign-in).
        ChangeNotifierProvider(
          create: (_) => CartService()
            ..bindToAuth(FirebaseAuth.instance, FirebaseFirestore.instance),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoritesService()
            ..bindToAuth(FirebaseAuth.instance, FirebaseFirestore.instance),
        ),
      ],
      child: const App(),
    ),
  );
}

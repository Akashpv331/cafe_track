


import 'package:coffee_shop/views/favorite_screen.dart';
import 'package:coffee_shop/views/map_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'controllers/favorites_controller.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FavoritesController(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(primaryColor: Colors.amber),
        initialRoute: '/',
        routes: {
          '/': (_) => HomeScreen(),
          '/favorites': (_) => const FavoritesScreen(),
        },
      ),
    );
  }
}

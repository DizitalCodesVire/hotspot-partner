import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'fashionPartFiles/startPageScreen.dart';
import 'user_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => UserProvider(),
      child: const FashionPartner(),
    ),
  );
}

class FashionPartner extends StatelessWidget {
  const FashionPartner({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fashion Partner',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.white,
        ),
      ),
      home: const StartPageScreen(),
    );
  }
}

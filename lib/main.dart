import 'package:flutter/material.dart';
import 'package:odoo_api_project/Screens/home_screen.dart';

import 'Widgets/receipt_card.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Warehouse App',
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}


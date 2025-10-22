import 'package:flutter/material.dart';
import 'src/pages/login_page.dart';
import 'src/pages/register_page.dart';
import 'src/pages/home_page.dart';

void main() {
  runApp(const GeoPontoApp());
}

class GeoPontoApp extends StatelessWidget {
  const GeoPontoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeoPonto',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
      },
    );
  }
}

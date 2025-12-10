import 'package:anached_denya/screens/add_container_screen.dart';
import 'package:anached_denya/screens/edit_container_screen.dart';
import 'package:anached_denya/screens/home_screen.dart';
import 'package:flutter/material.dart';

void main() async {
  runApp(const AnacheadDynea());
}

class AnacheadDynea extends StatelessWidget {
  const AnacheadDynea({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // نستخدم onGenerateRoute لتمرير بيانات إلى شاشة التعديل بسهولة
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case '/add':
            return MaterialPageRoute(
              builder: (_) => const AddContainerScreen(songData: {}),
            );
          case '/edit':
            final args = settings.arguments as Map<String, dynamic>? ?? {};
            return MaterialPageRoute(
              builder: (_) => EditContainerScreen(songData: args),
            );
          default:
            // أي route غير معروف يرجع للصفحة الرئيسية
            return MaterialPageRoute(builder: (_) => const HomeScreen());
        }
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

const String STUDENT_NAME = 'Nguyễn Thị Yên';
const String STUDENT_ID = '2351160567';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TH3 Menu App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      home: HomeScreen(appBarTitle: 'TH3 - $STUDENT_NAME - $STUDENT_ID'),
    );
  }
}

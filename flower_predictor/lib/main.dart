import 'package:flutter/material.dart';
import 'flowers_predictor.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flower Classifier',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: FlowerPredictor(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:pue7/screens/home_screen.dart';
import 'package:pue7/services/data_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Проверка наличия файла данных
  try {
    await DataService().loadPUEData();
    print('✅ Данные ПУЭ успешно загружены');
  } catch (e) {
    print('❌ Ошибка загрузки данных: $e');
  }
  
  runApp(const PUEApp());
}

class PUEApp extends StatelessWidget {
  const PUEApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ПУЭ - Правила Устройства Электроустановок',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
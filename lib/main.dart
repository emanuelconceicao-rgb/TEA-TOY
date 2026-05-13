import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart'; // Importante para inicializar
import 'screens/login_screen.dart';

void main() async {
  // 1. Garante que os plugins do Flutter estejam prontos antes do app começar
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializa o Firebase (como fizemos o passo manual, ele buscará o google-services.json)
  try {
    await Firebase.initializeApp();
    print("Conexão com Firebase estabelecida com sucesso!");
  } catch (e) {
    print("Erro ao inicializar Firebase: $e");
  }

  runApp(const TeaToy());
}

class TeaToy extends StatelessWidget {
  const TeaToy({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TEA TOY',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
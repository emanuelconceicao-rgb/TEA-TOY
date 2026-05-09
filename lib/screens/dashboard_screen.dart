import 'package:flutter/material.dart';
import 'register_student_screen.dart';
import 'home_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Lista que guardará os alunos cadastrados durante o uso do app
  List<String> listaAlunosGlobal = ["João Silva", "Maria Oliveira"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D), // Mantendo o padrão laranja
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "MENU PRINCIPAL",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Logo Centralizada
            Center(
              child: Image.asset("assets/images/logo.png", width: 220),
            ),
            const SizedBox(height: 40),
            
            const Text(
              "O que deseja fazer hoje?",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white, // Texto em branco para contrastar com o laranja
              ),
            ),
            const SizedBox(height: 30),

            // BOTÃO CONECTAR BRINQUEDO (Padrão Visual da CategoryScreen)
            _itemMenu(
              context,
              texto: "Conectar Brinquedo",
              subtitulo: "Sincronizar com TEA-TOY",
              icon: Icons.sensors,
              corIcone: Colors.green,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HomeScreen(alunosIniciais: listaAlunosGlobal),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            // BOTÃO CADASTRAR ALUNO
            _itemMenu(
              context,
              texto: "Cadastrar Aluno",
              subtitulo: "Adicionar nova criança",
              icon: Icons.person_add_alt_1,
              corIcone: Colors.blue,
              onPressed: () async {
                final String? novoNome = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterStudentScreen()),
                );

                if (novoNome != null && novoNome.isNotEmpty) {
                  setState(() {
                    listaAlunosGlobal.add(novoNome);
                  });
                }
              },
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Widget de botão estilizado conforme o padrão das categorias
  Widget _itemMenu(BuildContext context, 
      {required String texto, 
      required String subtitulo,
      required IconData icon, 
      required Color corIcone,
      required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 90,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF6750A4),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: Row(
          children: [
            // Círculo com o ícone
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6750A4).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: const Color(0xFF6750A4)),
            ),
            const SizedBox(width: 20),
            // Textos
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    texto,
                    style: const TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  Text(
                    subtitulo,
                    style: TextStyle(
                      fontSize: 14, 
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}
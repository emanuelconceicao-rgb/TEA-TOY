import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'register_student_screen.dart';
import 'home_screen.dart';
import 'manage_students_screen.dart'; // Importe a nova tela que vamos criar

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final String? uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "MENU PRINCIPAL",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Color.fromARGB(255, 10, 10, 10)),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (!mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Center(child: Image.asset("assets/images/logo.png", width: 220)),
            const SizedBox(height: 40),
            
            const Text(
              "O que deseja fazer hoje?",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 30),

            // BOTÃO 1: CONECTAR
            _itemMenu(
              context,
              texto: "Conectar Brinquedo",
              subtitulo: "Sincronizar com TEA-TOY",
              icon: Icons.sensors,
              onPressed: () async {
                var snapshot = await FirebaseFirestore.instance
                    .collection('alunos')
                    .where('userId', isEqualTo: uid)
                    .get();

                List<String> nomesAlunos = snapshot.docs.map((doc) => doc['nome'].toString()).toList();

                if (!mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => HomeScreen(alunosIniciais: nomesAlunos)),
                );
              },
            ),

            const SizedBox(height: 15),

            // BOTÃO 2: CADASTRAR
            _itemMenu(
              context,
              texto: "Cadastrar Aluno",
              subtitulo: "Adicionar nova criança",
              icon: Icons.person_add_alt_1,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterStudentScreen()),
                );
              },
            ),
            
            const SizedBox(height: 15),

            // NOVO BOTÃO 3: GERENCIAR ALUNOS (Transformamos a lista nisso)
            _itemMenu(
              context,
              texto: "Gerenciar Alunos",
              subtitulo: "Visualizar e remover cadastros",
              icon: Icons.assignment_ind,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ManageStudentsScreen()),
                );
              },
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _itemMenu(BuildContext context, 
      {required String texto, 
      required String subtitulo,
      required IconData icon, 
      required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 90,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF6750A4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          elevation: 4,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF6750A4).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 30, color: const Color(0xFF6750A4)),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(texto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF333333))),
                  Text(subtitulo, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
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
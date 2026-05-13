import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'register_screen.dart'; 
import 'dashboard_screen.dart';
import 'faq_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final loginController = TextEditingController(); 
  final senhaController = TextEditingController();
  bool _carregando = false;
  bool _obscureText = true; 

  // Variáveis para armazenar as mensagens de erro fora dos campos
  String? _erroLogin;
  String? _erroSenha;

  void _entrar() async {
    // Resetar erros antes de validar
    setState(() {
      _erroLogin = null;
      _erroSenha = null;
    });

    if (_formKey.currentState!.validate()) {
      setState(() => _carregando = true);
      String emailFinal = loginController.text.trim();

      try {
        if (!emailFinal.contains('@')) {
          var busca = await FirebaseFirestore.instance
              .collection('usuarios')
              .where('usuario', isEqualTo: emailFinal)
              .get();

          if (busca.docs.isEmpty) {
            throw 'Usuário não encontrado';
          }
          emailFinal = busca.docs.first.get('email');
        }

        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailFinal,
          password: senhaController.text.trim(),
        );

        if (!mounted) return;
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const DashboardScreen()),
        );

      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Login ou senha incorretos"), backgroundColor: Colors.red),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => _carregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D), 
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "TEA-TOY",
                  style: TextStyle(
                    fontSize: 48,
                    fontFamily: 'Comic Sans MS', 
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFFFFF8D),
                    shadows: [Shadow(color: Colors.black26, offset: Offset(2, 2), blurRadius: 4)],
                  ),
                ),
                const SizedBox(height: 40),

                // CAMPO LOGIN
                _buildTextField(
                  hint: "E-mail ou Usuário",
                  controller: loginController,
                  icon: Icons.person,
                  erroExterno: _erroLogin,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      setState(() => _erroLogin = "Informe o login");
                      return ""; // Retorno vazio para indicar erro sem texto interno
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: 15),

                // CAMPO SENHA
                _buildTextField(
                  hint: "Senha",
                  controller: senhaController,
                  icon: Icons.lock,
                  isSenha: true,
                  erroExterno: _erroSenha,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      setState(() => _erroSenha = "Informe a senha");
                      return "";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                if (_carregando)
                  const CircularProgressIndicator(color: Colors.white)
                else
                  SizedBox(
                    width: 300,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _entrar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        foregroundColor: const Color.fromARGB(255, 233, 233, 233),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 4,
                      ),
                      child: const Text(
                        "ENTRAR",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const FaqScreen()),
                    );
                  },
                  child: const Text(
                    "Ajuda / FAQ",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),

                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const RegisterScreen()),
                    );
                  },
                  child: const Text(
                    "Não tem conta? Criar conta",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // WIDGET COM ERRO EXTERNO
  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?) validator,
    bool isSenha = false,
    String? erroExterno,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 300,
          child: TextFormField(
            controller: controller,
            obscureText: isSenha ? _obscureText : false,
            validator: validator,
            style: const TextStyle(color: Colors.black),
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: Colors.black54),
              suffixIcon: isSenha
                  ? IconButton(
                      icon: Icon(
                        _obscureText ? Icons.visibility_off : Icons.visibility,
                        color: Colors.black54,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureText = !_obscureText;
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFFD9D9D9),
              // Esconde o erro interno (dentro do campo cinza)
              errorStyle: const TextStyle(height: 0, fontSize: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.black, width: 1),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Colors.red, width: 2),
              ),
            ),
          ),
        ),
        // Mostra o erro fora do campo se existir
        if (erroExterno != null)
          Padding(
            padding: const EdgeInsets.only(left: 15, top: 5),
            child: Text(
              erroExterno,
              style: const TextStyle(
                color: Colors.black, // Estilo conforme sua imagem
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}
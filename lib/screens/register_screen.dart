import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final nomeController = TextEditingController();
  final usuarioController = TextEditingController(); 
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();
  final instituicaoController = TextEditingController();

  bool _estaCarregando = false;
  bool _obscureText = true;

  // --- LÓGICA DE CADASTRO ---
  void _cadastrar() async {
    if (_formKey.currentState!.validate()) {
      
      if (senhaController.text != confirmarSenhaController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("As senhas não coincidem"), backgroundColor: Colors.red),
        );
        return;
      }

      setState(() => _estaCarregando = true);

      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
          email: emailController.text.trim(),
          password: senhaController.text.trim(),
        );

        await FirebaseFirestore.instance
            .collection('usuarios')
            .doc(userCredential.user!.uid) 
            .set({
          'nome': nomeController.text.trim(),
          'usuario': usuarioController.text.trim(),
          'email': emailController.text.trim(),
          'instituicao': instituicaoController.text.trim(),
          'dataCriacao': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Cadastro realizado com sucesso!")),
        );
        
        Navigator.pop(context);

      } on FirebaseAuthException catch (e) {
        String mensagem = "Erro ao cadastrar";
        if (e.code == 'email-already-in-use') mensagem = "Este e-mail já está cadastrado";
        if (e.code == 'weak-password') mensagem = "A senha é muito fraca";

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(mensagem), backgroundColor: Colors.red),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.red),
        );
      } finally {
        if (mounted) setState(() => _estaCarregando = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D), // Fundo Laranja Padrão
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: const Text("CRIAR CONTA", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text(
                  "Preencha os dados abaixo",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
                const SizedBox(height: 30),

                _buildTextField(
                  hint: "Nome Completo",
                  controller: nomeController,
                  icon: Icons.person_outline,
                  validator: (v) => v!.isEmpty ? "Preencha o nome" : null,
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  hint: "Nome de Usuário",
                  controller: usuarioController,
                  icon: Icons.alternate_email,
                  validator: (v) => v!.isEmpty ? "Preencha o usuário" : null,
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  hint: "Instituição",
                  controller: instituicaoController,
                  icon: Icons.school_outlined,
                  validator: (v) => v!.isEmpty ? "Preencha a instituição" : null,
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  hint: "E-mail",
                  controller: emailController,
                  icon: Icons.email_outlined,
                  validator: (v) => !v!.contains("@") ? "E-mail inválido" : null,
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  hint: "Senha",
                  controller: senhaController,
                  icon: Icons.lock_outline,
                  isSenha: true,
                  validator: (v) => v!.length < 6 ? "Mínimo 6 caracteres" : null,
                ),
                const SizedBox(height: 15),

                _buildTextField(
                  hint: "Confirmar Senha",
                  controller: confirmarSenhaController,
                  icon: Icons.lock_reset,
                  isSenha: true,
                  validator: (v) => v!.isEmpty ? "Confirme a senha" : null,
                ),
                
                const SizedBox(height: 40),

                _estaCarregando 
                ? const CircularProgressIndicator(color: Colors.white)
                : SizedBox(
                    width: 300,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _cadastrar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 0, 0, 0), // Botão Preto
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        elevation: 4,
                      ),
                      child: const Text("FINALIZAR CADASTRO", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // O SEU WIDGET PADRONIZADO
  Widget _buildTextField({
    required String hint,
    required TextEditingController controller,
    required IconData icon,
    required String? Function(String?) validator,
    bool isSenha = false,
  }) {
    return SizedBox(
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
                  onPressed: () => setState(() => _obscureText = !_obscureText),
                )
              : null,
          filled: true,
          fillColor: const Color(0xFFD9D9D9),
          errorStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.black, width: 1),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final nomeController = TextEditingController();
  final usuarioController = TextEditingController(); // NOVO CONTROLLER
  final emailController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();
  final instituicaoController = TextEditingController();

  void _cadastrar() {
    if (_formKey.currentState!.validate()) {
      if (senhaController.text != confirmarSenhaController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("As senhas não coincidem")),
        );
        return;
      }

      // Sucesso
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Cadastro realizado!")),
      );
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    nomeController.dispose();
    usuarioController.dispose(); // DISPOSE DO NOVO CONTROLLER
    emailController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
    instituicaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D),
      appBar: AppBar(
        title: const Text("Cadastro"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Image.asset(
                    "assets/images/logo.png",
                    width: 150,
                  ),
                  const SizedBox(height: 30),
                  const Text(
                    "Criar Conta",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Campo Nome
                  _campo(
                    hint: "Nome Completo",
                    controller: nomeController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Informe seu nome";
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  // NOVO CAMPO: Nome de Usuário
                  _campo(
                    hint: "Nome de Usuário",
                    controller: usuarioController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Crie um nome de usuário";
                      if (value.length < 3) return "Muito curto (mín. 3)";
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _campo(
                    hint: "Email",
                    controller: emailController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Informe seu e-mail";
                      if (!value.contains("@") || !value.contains(".")) {
                        return "E-mail inválido";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _campo(
                    hint: "Instituição",
                    controller: instituicaoController,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Informe a instituição";
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _campo(
                    hint: "Senha",
                    controller: senhaController,
                    isSenha: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Crie uma senha";
                      if (value.length < 6) return "Mínimo 6 caracteres";
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _campo(
                    hint: "Confirmar Senha",
                    controller: confirmarSenhaController,
                    isSenha: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) return "Confirme a senha";
                      if (value != senhaController.text) return "Senhas diferentes";
                      return null;
                    },
                  ),
                  const SizedBox(height: 30),

                  ElevatedButton(
                    onPressed: _cadastrar,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 80,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: const Text(
                      "Cadastrar",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),

                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Já tenho conta",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _campo({
    required String hint,
    required TextEditingController controller,
    required String? Function(String?) validator,
    bool isSenha = false,
  }) {
    return SizedBox(
      width: 280,
      child: TextFormField(
        controller: controller,
        obscureText: isSenha,
        validator: validator,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFD9D9D9),
          errorStyle: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: const BorderSide(color: Colors.red, width: 2.5),
          ),
        ),
      ),
    );
  }
}
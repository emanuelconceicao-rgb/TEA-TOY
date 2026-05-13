import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import para pegar o ID do usuário

class RegisterStudentScreen extends StatefulWidget {
  const RegisterStudentScreen({super.key});

  @override
  State<RegisterStudentScreen> createState() => _RegisterStudentScreenState();
}

class _RegisterStudentScreenState extends State<RegisterStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _idadeController = TextEditingController();
  final _observacaoController = TextEditingController();
  String _nivelSelecionado = 'Nivel 1';
  
  String? _erroNome;
  String? _erroIdade;

  void _confirmarCadastro() async {
    setState(() {
      _erroNome = null;
      _erroIdade = null;
    });

    if (_formKey.currentState!.validate()) {
      try {
        // PEGANDO O UID DO USUÁRIO LOGADO
        String uid = FirebaseAuth.instance.currentUser!.uid;

        // SALVANDO NO FIREBASE COM O userId
        await FirebaseFirestore.instance.collection('alunos').add({
          'nome': _nomeController.text.trim(),
          'idade': _idadeController.text.trim(),
          'nivel': _nivelSelecionado,
          'observacao': _observacaoController.text.trim(),
          'userId': uid, // O segredo para separar os dados está aqui!
          'dataCadastro': FieldValue.serverTimestamp(),
        });

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Aluno cadastrado com sucesso!"), backgroundColor: Colors.green),
        );

        Navigator.pop(context); 

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erro ao salvar: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _idadeController.dispose();
    _observacaoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D),
      appBar: AppBar(
        title: const Text("CADASTRAR ALUNO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Icon(Icons.assignment_ind, size: 100, color: Colors.white),
                const SizedBox(height: 30),
                
                _buildField(
                  hint: "Nome Completo do Aluno",
                  controller: _nomeController,
                  icon: Icons.person,
                  erroExterno: _erroNome,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      setState(() => _erroNome = "Informe o nome");
                      return "";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                _buildField(
                  hint: "Idade",
                  controller: _idadeController,
                  icon: Icons.cake,
                  erroExterno: _erroIdade,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      setState(() => _erroIdade = "Informe a idade");
                      return "";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),

                Container(
                  width: 320,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _nivelSelecionado,
                      isExpanded: true,
                      items: ['Nivel 1', 'Nivel 2', 'Nivel 3'].map((val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                      onChanged: (val) => setState(() => _nivelSelecionado = val!),
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                _buildField(
                  hint: "Observações",
                  controller: _observacaoController,
                  icon: Icons.note_alt,
                  maxLines: 3,
                  validator: (v) => null,
                ),
                const SizedBox(height: 40),

                SizedBox(
                  width: 300,
                  height: 60,
                  child: ElevatedButton(
                    onPressed: _confirmarCadastro,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: const Text("SALVAR ALUNO", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String hint, 
    required TextEditingController controller, 
    required IconData icon, 
    required String? Function(String?) validator, 
    TextInputType keyboardType = TextInputType.text, 
    int maxLines = 1,
    String? erroExterno,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 320,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            maxLines: maxLines,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: const Color(0xFF6750A4)),
              hintText: hint,
              filled: true,
              fillColor: Colors.white,
              errorStyle: const TextStyle(height: 0, fontSize: 0), 
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            ),
          ),
        ),
        if (erroExterno != null)
          Padding(
            padding: const EdgeInsets.only(left: 20, top: 5),
            child: Text(erroExterno, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 13)),
          ),
      ],
    );
  }
}
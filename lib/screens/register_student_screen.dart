import 'package:flutter/material.dart';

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

  void _confirmarCadastro() {
    if (_formKey.currentState!.validate()) {
      // SUCESSO: Retorna o nome para a tela anterior (Dashboard)
      Navigator.pop(context, _nomeController.text);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Aluno ${_nomeController.text} cadastrado com sucesso!"),
          backgroundColor: const Color(0xFF6750A4),
        ),
      );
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
                  validator: (value) => (value == null || value.isEmpty) ? "Informe o nome" : null,
                ),
                const SizedBox(height: 15),
                _buildField(
                  hint: "Idade",
                  controller: _idadeController,
                  icon: Icons.cake,
                  keyboardType: TextInputType.number,
                  validator: (value) => (value == null || value.isEmpty) ? "Informe a idade" : null,
                ),
                const SizedBox(height: 15),
                // DROPDOWN (Mesmo código seu)
                Container(
                  width: 320, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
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
                  validator: (value) => null,
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity, height: 60,
                  child: ElevatedButton(
                    onPressed: _confirmarCadastro,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25))),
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

  Widget _buildField({required String hint, required TextEditingController controller, required IconData icon, required String? Function(String?) validator, TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Container(
      width: 320,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]),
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
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        ),
      ),
    );
  }
}
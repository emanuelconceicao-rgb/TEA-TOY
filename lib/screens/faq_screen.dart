import 'package:flutter/material.dart';
import 'status_screen.dart';
import 'validate_product_screen.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8D3A8), // Cor mantida conforme identidade
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "TEA - TOY",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 24),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Text(
                "Central de Ajuda (FAQ)",
                style: TextStyle(fontSize: 16, color: Colors.black54, fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(height: 30),

            // Seção de Perguntas
            _pergunta(
              icon: Icons.verified_user_outlined,
              pergunta: "Como realizar a validação do brinquedo?",
              resposta: "Acesse a tela de validação, digite o código presente na etiqueta física do seu TEA TOY e clique em 'Validar'.",
            ),
            _pergunta(
              icon: Icons.support_agent_outlined,
              pergunta: "Como abrir um chamado de suporte?",
              resposta: "Clique no botão 'Abrir Chamado' abaixo. Se o seu ID estiver ilegível, utilize a opção 'Não tenho o ID' dentro da tela de validação.",
            ),
            _pergunta(
              icon: Icons.person_add_alt_1_outlined,
              pergunta: "Como realizar o cadastro?",
              resposta: "Na tela de login, selecione 'Criar conta'. Você precisará de um e-mail válido e definir uma senha segura.",
            ),
            _pergunta( // ✨ Nova pergunta útil
              icon: Icons.qr_code_scanner,
              pergunta: "Onde encontro o ID do meu brinquedo?",
              resposta: "O ID é um código alfanumérico (Ex: TEA-1234) localizado na base plástica do brinquedo.",
            ),

            const SizedBox(height: 40),

            // Seção de Ações (Botões mais modernos)
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ValidateProductScreen())),
              icon: const Icon(Icons.add_comment_rounded),
              label: const Text("Abrir Chamado"),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6750A4), // Roxo para destaque
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatusScreen())),
              icon: const Icon(Icons.assignment_outlined),
              label: const Text("Status do Chamado"),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF6750A4)),
                foregroundColor: const Color(0xFF6750A4),
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _pergunta({required IconData icon, required String pergunta, required String resposta}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7), // Branco translúcido fica mais clean que o cinza
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ExpansionTile(
        leading: Icon(icon, color: const Color(0xFF6750A4)),
        shape: const Border(), // Remove a linha de borda padrão do ExpansionTile
        title: Text(
          pergunta,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              resposta,
              style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
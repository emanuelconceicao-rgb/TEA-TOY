import 'package:flutter/material.dart';
import 'support_screen.dart';

class ValidateProductScreen extends StatefulWidget {
  const ValidateProductScreen({super.key});

  @override
  State<ValidateProductScreen> createState() => _ValidateProductScreenState();
}

class _ValidateProductScreenState extends State<ValidateProductScreen> {
  String produtoSelecionado = "TEA TOY";
  final idController = TextEditingController();

  final List<String> idsValidos = ["TEA-00001", "TEA-00002", "TEA-6779"];

  void validar() {
    if (produtoSelecionado == "Nenhum produto") {
      _showSnackBar("Selecione um produto válido");
      return;
    }
    if (!idsValidos.contains(idController.text)) {
      _showSnackBar("ID não encontrado. Verifique a etiqueta.");
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SupportScreen(idProduto: idController.text)),
    );
  }

  void _showSnackBar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Fundo levemente cinza para destacar o card
      appBar: AppBar(
        title: const Text("Validar Produto", style: TextStyle(color: Colors.black87)),
        backgroundColor: const Color(0xFFE8D3A8),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black87),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // ✨ Elemento Visual Adicionado
            const Icon(Icons.qr_code_scanner_rounded, size: 80, color: Color(0xFF6750A4)),
            const SizedBox(height: 10),
            const Text(
              "Quase lá!",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const Text("Precisamos validar seu TEA TOY"),
            const SizedBox(height: 30),

            // 📦 Card de Formulário
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Selecione o Brinquedo", style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButtonFormField<String>(
                    value: produtoSelecionado,
                    decoration: const InputDecoration(enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey))),
                    items: ["TEA TOY", "Nenhum produto"].map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
                    onChanged: (value) => setState(() => produtoSelecionado = value!),
                  ),
                  const SizedBox(height: 25),
                  const Text("ID do Produto", style: TextStyle(fontWeight: FontWeight.bold)),
                  TextField(
                    controller: idController,
                    decoration: const InputDecoration(
                      hintText: "Ex: TEA-00000",
                      helperText: "Verifique a etiqueta na base do brinquedo.",
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🔘 Botão de Ação Principal
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: validar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6750A4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Validar Brinquedo", style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            ),

            const SizedBox(height: 15),

            // 💡 Rota de Exceção (Ajustada para o seu plano de UX)
            TextButton.icon(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportScreen(idProduto: "ID_DANIFICADO")));
              },
              icon: const Icon(Icons.help_outline, size: 18),
              label: const Text("Etiqueta danificada ou sem ID"),
              style: TextButton.styleFrom(foregroundColor: Colors.blueGrey),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; 
import 'package:cloud_firestore/cloud_firestore.dart'; 
import '../services/email_service.dart';

class SupportScreen extends StatefulWidget {
  final String idProduto;

  const SupportScreen({super.key, required this.idProduto});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  // Controllers
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final descricaoController = TextEditingController();
  final produtoController = TextEditingController(text: "TEA TOY");
  
  bool isLoading = false;

  // Função para gerar protocolo único
  String gerarProtocolo() {
    final agora = DateTime.now();
    return "CH${agora.millisecondsSinceEpoch}";
  }

  // Lógica de Envio de E-mail com Validação e Gravação no Banco
  void enviarChamado() async {
    // 1. Validação básica de campos vazios
    if (nomeController.text.trim().isEmpty || 
        emailController.text.trim().isEmpty || 
        descricaoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor, preencha todos os campos")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      // 2. VALIDAÇÃO DE SEGURANÇA: Verificar se o e-mail consta na coleção 'usuarios'
      final queryEmail = await FirebaseFirestore.instance
          .collection('usuarios') 
          .where('email', isEqualTo: emailController.text.trim().toLowerCase())
          .get();

      if (queryEmail.docs.isEmpty) {
        if (!mounted) return;
        setState(() => isLoading = false);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("E-mail não encontrado em nossa base de usuários."),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // 3. GERAÇÃO DE PROTOCOLO E GRAVAÇÃO NO BANCO
      String protocolo = gerarProtocolo();

      // Salva o chamado no Firestore para consulta na tela de Status
      await FirebaseFirestore.instance.collection('chamados').doc(protocolo).set({
        'protocolo': protocolo,
        'clienteNome': nomeController.text.trim(),
        'clienteEmail': emailController.text.trim().toLowerCase(),
        'produto': produtoController.text,
        'idProduto': widget.idProduto,
        'descricao': descricaoController.text.trim(),
        'status': 1, // Status inicial: Em análise
        'dataAbertura': FieldValue.serverTimestamp(),
      });

      // 4. ENVIO DOS E-MAILS
      // Enviar para o Suporte
      await EmailService.enviarEmail(
        templateId: 'template_g9vj89q',
        toEmail: 'emanuel.n.conceicao@ba.estudante.senai.br',
        name: "Suporte TEA TOY", 
        protocolo: protocolo,
        message: "NOVO CHAMADO RECEBIDO\n\n"
            "Cliente: ${nomeController.text}\n"
            "E-mail: ${emailController.text}\n"
            "Produto: ${produtoController.text}\n"
            "ID: ${widget.idProduto}\n"
            "Descrição: ${descricaoController.text}",
      );

      // Enviar para o Cliente
      await EmailService.enviarEmail(
        templateId: 'template_g9vj89q',
        toEmail: emailController.text.trim(),
        name: nomeController.text, 
        protocolo: protocolo,
        message: "Olá ${nomeController.text}!\n\n"
            "Recebemos seu chamado com sucesso.\n"
            "Protocolo de acompanhamento: $protocolo\n"
            "Nossa equipe analisará sua solicitação em até 48 horas.",
      );

      if (!mounted) return;
      setState(() => isLoading = false);

      // Feedback de Sucesso
      _exibirDialogSucesso(protocolo);

    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao processar chamado: $e"), backgroundColor: Colors.red),
      );
    }
  }

  void _exibirDialogSucesso(String protocolo) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text("Sucesso!"),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Chamado enviado, ${nomeController.text}!"),
            const SizedBox(height: 15),
            const Text("Seu protocolo:", style: TextStyle(fontWeight: FontWeight.bold)),
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      protocolo,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20, color: Color(0xFF6750A4)),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: protocolo));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Protocolo copiado!")),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Text("Verifique sua caixa de entrada."),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); 
              Navigator.pop(context); 
            },
            child: const Text("OK", style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Abrir Chamado", style: TextStyle(color: Colors.black87)),
        backgroundColor: const Color(0xFFE8D3A8),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: const Color(0xFF6750A4).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF6750A4).withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF6750A4)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Produto: ${produtoController.text} | ID: ${widget.idProduto}",
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6750A4)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: nomeController,
                    decoration: const InputDecoration(
                      labelText: "Seu Nome Completo",
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: "Seu E-mail",
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: descricaoController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: "Descrição do Problema",
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : enviarChamado,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6750A4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Enviar Chamado",
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    descricaoController.dispose();
    produtoController.dispose();
    super.dispose();
  }
}
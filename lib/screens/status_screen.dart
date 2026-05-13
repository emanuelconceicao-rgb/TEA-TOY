import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  final TextEditingController _buscaController = TextEditingController();
  bool _exibirStatus = false;
  bool _isLoading = false;
  
  // Dados do chamado vindos do banco
  Map<String, dynamic>? _dadosChamado;

  Future<void> _buscarChamado() async {
    // Convertemos para minúsculas para garantir a compatibilidade com o que foi salvo
    String valor = _buscaController.text.trim().toLowerCase();

    if (valor.isEmpty) {
      _showSnackBar("Por favor, preencha o campo de busca");
      return;
    }

    setState(() {
      _isLoading = true;
      _exibirStatus = false; // Reseta a tela caso seja uma nova busca
    });

    try {
      QuerySnapshot query;

      // Lógica de busca: E-mail ou Protocolo
      if (valor.contains('@')) {
        // BUSCA POR E-MAIL
        // Nota: Se o app não retornar nada, verifique se você criou o Índice no Console do Firebase
        query = await FirebaseFirestore.instance
            .collection('chamados')
            .where('clienteEmail', isEqualTo: valor)
            .orderBy('dataAbertura', descending: true)
            .limit(1)
            .get();
      } else {
        // BUSCA POR PROTOCOLO
        // Convertemos para Maiúsculas pois os protocolos são salvos como CH...
        query = await FirebaseFirestore.instance
            .collection('chamados')
            .where('protocolo', isEqualTo: valor.toUpperCase())
            .get();
      }

      if (query.docs.isNotEmpty) {
        setState(() {
          _dadosChamado = query.docs.first.data() as Map<String, dynamic>;
          _exibirStatus = true;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
        _showSnackBar("Nenhum chamado encontrado. Verifique os dados digitados.");
      }
    } catch (e) {
      setState(() => _isLoading = false);
      
      // Tratamento amigável para erro de Índice do Firebase
      if (e.toString().contains("FAILED_PRECONDITION")) {
        _showSnackBar("Configuração pendente no banco. Verifique o log do sistema.");
        print("ERRO DE ÍNDICE: Clique no link que aparece no seu Debug Console para criar o índice necessário.");
      } else {
        _showSnackBar("Erro ao consultar: $e");
      }
    }
  }

  void _showSnackBar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem), 
        backgroundColor: Colors.redAccent,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("Status do Chamado"),
        backgroundColor: const Color(0xFFE8D3A8),
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _exibirStatus ? _buildTimeline() : _buildSearchScreen(),
      ),
    );
  }

  /// 1️⃣ TELA DE BUSCA
  Widget _buildSearchScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 50),
          const Icon(Icons.manage_search_rounded, size: 80, color: Color(0xFF6750A4)),
          const SizedBox(height: 20),
          const Text("Rastrear Chamado", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          const Text(
            "Informe seu e-mail ou protocolo para localizar seu atendimento.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _buscaController,
            decoration: InputDecoration(
              labelText: "Número de Protocolo",
              hintText: "Ex: CH123456 ou nome@email.com",
              prefixIcon: const Icon(Icons.badge_outlined),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _buscarChamado,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6750A4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: _isLoading 
                ? const SizedBox(
                    height: 20, 
                    width: 20, 
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  )
                : const Text("Consultar Agora", style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  /// 2️⃣ TELA DE STATUS (DINÂMICA)
  Widget _buildTimeline() {
    int statusAtual = _dadosChamado?['status'] ?? 0;
    String protocolo = _dadosChamado?['protocolo'] ?? "N/A";

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            color: const Color(0xFFE8D3A8).withOpacity(0.4),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  const Icon(Icons.assignment_turned_in_outlined, color: Color(0xFF6750A4)),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Protocolo Localizado:", style: TextStyle(fontSize: 12)),
                        Text(protocolo, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        Text("Cliente: ${_dadosChamado?['clienteNome'] ?? 'Não informado'}", style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Text("Histórico de Atualizações", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          
          _buildStep(0, "Abertura do chamado", "Seu chamado foi registrado com sucesso.", statusAtual >= 0, statusAtual),
          _buildStep(1, "Em análise", "Nossa equipe técnica já recebeu os dados.", statusAtual >= 1, statusAtual),
          _buildStep(2, "Reparo em andamento", "Estamos trabalhando na solução do problema.", statusAtual >= 2, statusAtual),
          _buildStep(3, "Finalizado", "O suporte foi concluído.", statusAtual >= 3, statusAtual),
          
          const SizedBox(height: 40),
          Center(
            child: TextButton.icon(
              onPressed: () => setState(() => _exibirStatus = false),
              icon: const Icon(Icons.arrow_back),
              label: const Text("Nova consulta"),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStep(int index, String title, String subtitle, bool isDone, int statusAtual) {
    bool isCurrent = index == statusAtual;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isDone ? (isCurrent ? const Color(0xFF6750A4) : Colors.green) : Colors.grey[300],
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDone ? (isCurrent ? Icons.access_time : Icons.check) : Icons.lock_outline,
                size: 18,
                color: Colors.white,
              ),
            ),
            if (index != 3)
              Container(
                width: 2,
                height: 50,
                color: (isDone && statusAtual > index) ? Colors.green : Colors.grey[300],
              ),
          ],
        ),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isDone ? Colors.black87 : Colors.grey,
                ),
              ),
              Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}
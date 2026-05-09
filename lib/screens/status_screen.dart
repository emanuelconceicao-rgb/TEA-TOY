import 'package:flutter/material.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({super.key});

  @override
  State<StatusScreen> createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  final TextEditingController _buscaController = TextEditingController();
  bool _exibirStatus = false;
  String _tipoBusca = ""; 

  // Simulação de progresso do chamado
  int _currentStep = 1; 

  void _buscarChamado() {
    String valor = _buscaController.text.trim();

    if (valor.isEmpty) {
      _showSnackBar("Por favor, preencha o campo de busca");
      return;
    }

    // Lógica para identificar se é E-mail ou Protocolo
    if (valor.contains('@')) {
      _tipoBusca = "E-mail: $valor";
      setState(() => _exibirStatus = true);
    } else if (valor.toUpperCase().startsWith("CH")) {
      _tipoBusca = "Protocolo: ${valor.toUpperCase()}";
      setState(() => _exibirStatus = true);
    } else {
      _showSnackBar("Insira um e-mail válido ou protocolo (Ex: CH12345)");
    }
  }

  void _showSnackBar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: Colors.redAccent),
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

  /// 1️⃣ TELA DE BUSCA (E-mail ou Protocolo)
  Widget _buildSearchScreen() {
    return Padding(
      padding: const EdgeInsets.all(30.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.manage_search_rounded, size: 80, color: Color(0xFF6750A4)),
          const SizedBox(height: 20),
          const Text(
            "Rastrear Chamado",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            "Informe os dados abaixo para localizar seu atendimento em nossa base.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _buscaController,
            decoration: InputDecoration(
              labelText: "E-mail ou Número de Protocolo",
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
              onPressed: _buscarChamado,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6750A4),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("Consultar Agora", style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  /// 2️⃣ TELA DE STATUS (LINHA DO TEMPO)
  Widget _buildTimeline() {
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
                        const Text("Resultado da busca para:", style: TextStyle(fontSize: 12)),
                        Text(_tipoBusca, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            "Histórico de Atualizações",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          
          _buildStep(0, "Abertura do chamado", "Seu chamado foi registrado com sucesso.", true),
          _buildStep(1, "Em análise", "Nossa equipe técnica já recebeu os dados.", true),
          _buildStep(2, "Reparo em andamento", "Estamos trabalhando na solução do problema.", false),
          _buildStep(3, "Finalizado", "O suporte foi concluído.", false),
          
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

  Widget _buildStep(int index, String title, String subtitle, bool isCompleted) {
    bool isCurrent = index == _currentStep;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isCompleted ? Colors.green : (isCurrent ? const Color(0xFF6750A4) : Colors.grey[300]),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted ? Icons.check : Icons.access_time,
                size: 18,
                color: Colors.white,
              ),
            ),
            if (index != 3)
              Container(
                width: 2,
                height: 50,
                color: isCompleted ? Colors.green : Colors.grey[300],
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
                  color: isCompleted || isCurrent ? Colors.black87 : Colors.grey,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}
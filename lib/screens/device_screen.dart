import 'package:flutter/material.dart';
import 'category_screen.dart';

class DeviceScreen extends StatefulWidget {
  final List<String> dispositivosConectados; 
  final List<String> alunosParaDropdown;

  const DeviceScreen({
    super.key, 
    required this.dispositivosConectados, 
    required this.alunosParaDropdown
  });

  @override
  State<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends State<DeviceScreen> {
  late List<String> dispositivos;
  String? alunoSelecionado;

  @override
  void initState() {
    super.initState();
    dispositivos = List.from(widget.dispositivosConectados); 
  }

  // Pop-up para quando o usuário esquece de selecionar o aluno
  void _mostrarErroSelecao() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.person_off, color: Colors.red, size: 40),
        title: const Text(
          "Aluno não selecionado",
          textAlign: TextAlign.center,
        ),
        content: const Text(
          "Por favor, selecione um aluno no topo da tela antes de iniciar a atividade com o brinquedo.",
          textAlign: TextAlign.center,
        ),
        actions: [
          Center( 
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "ENTENDI", 
                style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF6750A4)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarAvisoLimite() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Limite Atingido"),
        content: const Text("Você só pode conectar até 3 brinquedos."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D),
      appBar: AppBar(
        title: const Text("INICIAR ATIVIDADE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Selecione o Aluno:",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: alunoSelecionado,
                  isExpanded: true,
                  hint: const Text("Selecione um aluno"),
                  items: widget.alunosParaDropdown.map((String aluno) {
                    return DropdownMenuItem<String>(
                      value: aluno,
                      child: Text(aluno, style: const TextStyle(fontWeight: FontWeight.w500)),
                    );
                  }).toList(),
                  onChanged: (novoValor) {
                    setState(() {
                      alunoSelecionado = novoValor;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 30),
            const Text(
              "Brinquedos Conectados:",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: dispositivos.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: ListTile(
                      onTap: () {
                        if (alunoSelecionado == null) {
                          _mostrarErroSelecao();
                        } else {
                          // CORREÇÃO AQUI: Passando código e nome do aluno
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CategoryScreen(
                                codigo: dispositivos[index],
                                nomeAluno: alunoSelecionado!, // Nome passado via parâmetro
                              ),
                            ),
                          );
                        }
                      },
                      leading: const Icon(Icons.toys, color: Color(0xFF6750A4), size: 35),
                      title: Text(dispositivos[index], style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text("Toque para iniciar", style: TextStyle(color: Colors.green)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: () {
                  if (dispositivos.length >= 3) {
                    _mostrarAvisoLimite();
                  } else {
                    Navigator.pop(context, true); 
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text("CONECTAR MAIS UM", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6750A4),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
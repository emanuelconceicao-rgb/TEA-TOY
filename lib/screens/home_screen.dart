import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Import necessário para o Logout
import 'device_screen.dart';
import 'screen_scanner.dart';
import 'dashboard_screen.dart'; // Import para o botão de voltar funcionar

class HomeScreen extends StatefulWidget {
  final List<String> alunosIniciais;
  const HomeScreen({super.key, required this.alunosIniciais});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _controller = TextEditingController();
  List<String> meusDispositivos = [];
  
  // Lista de códigos permitidos
  final List<String> codigosPermitidos = ["TEA-00001", "TEA-00002", "TEA-6779"];

  // Função para exibir o Pop-up de erro
  void _mostrarErroCodigo(String codigoIncorreto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red, size: 30),
            SizedBox(width: 10),
            Text("Atenção", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          "O código '$codigoIncorreto' não pertence a um brinquedo homologado.\n\n"
          "Verifique se digitou corretamente ou tente escanear o QR Code novamente.",
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "OK",
              style: TextStyle(
                fontWeight: FontWeight.bold, 
                color: Color(0xFF6750A4),
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _abrirScanner() async {
    final String? codigoLido = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ScreenScanner()),
    );

    if (codigoLido != null && mounted) {
      setState(() {
        _controller.text = codigoLido; 
      });
      _confirmarCodigo(); 
    }
  }

  void _confirmarCodigo() async {
    String input = _controller.text.trim().toUpperCase();

    if (codigosPermitidos.contains(input)) {
      if (!meusDispositivos.contains(input)) {
        meusDispositivos.add(input);
      }

      final bool? querAdicionarMais = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DeviceScreen(
            dispositivosConectados: meusDispositivos,
            alunosParaDropdown: widget.alunosIniciais, 
          ),
        ),
      );

      if (querAdicionarMais == true && mounted) {
        setState(() => _controller.clear());
      }
    } else {
      _mostrarErroCodigo(input);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        // BOTÃO DE VOLTAR AJUSTADO
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
              (route) => false,
            );
          },
        ),
        // BOTÃO DE LOGOUT AJUSTADO
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () async {
              await FirebaseAuth.instance.signOut(); // Desloga do Firebase
              if (!mounted) return;
              // Volta para a tela inicial (Login) limpando a memória
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Text(
                "TEA-TOY",
                style: TextStyle(
                  fontSize: 60,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFDFD96),
                  shadows: [
                    Shadow(color: Colors.black26, offset: Offset(2, 2), blurRadius: 2)
                  ],
                ),
              ),
              const SizedBox(height: 40),

              Container(
                width: 320,
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _abrirScanner,
                      icon: const Icon(Icons.qr_code_scanner, color: Color(0xFF6750A4)),
                      label: const Text(
                        "LER QR-CODE", 
                        style: TextStyle(color: Color(0xFF6750A4), fontWeight: FontWeight.bold)
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    const Text(
                      "OU DIGITE O CÓDIGO", 
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                    ),
                    const SizedBox(height: 15),

                    TextField(
                      controller: _controller,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      decoration: InputDecoration(
                        hintText: "TEA-00000",
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20), 
                          borderSide: BorderSide.none
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    ElevatedButton(
                      onPressed: _confirmarCodigo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6750A4),
                        minimumSize: const Size(double.infinity, 55),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text(
                        "PRONTO", 
                        style: TextStyle(
                          color: Colors.white, 
                          fontSize: 18, 
                          fontWeight: FontWeight.bold
                        )
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
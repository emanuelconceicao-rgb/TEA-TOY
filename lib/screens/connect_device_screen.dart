import 'package:flutter/material.dart';
import 'dart:async';

class ConnectDeviceScreen extends StatefulWidget {
  const ConnectDeviceScreen({super.key});

  @override
  State<ConnectDeviceScreen> createState() => _ConnectDeviceScreenState();
}

class _ConnectDeviceScreenState extends State<ConnectDeviceScreen> with SingleTickerProviderStateMixin {
  bool _isScanning = false;
  bool _deviceFound = false;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    // Configura a animação de pulsação para o ícone de Bluetooth
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  void _startScan() {
    setState(() {
      _isScanning = true;
      _deviceFound = false;
    });

    // Simula uma busca de 3 segundos
    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _isScanning = false;
          _deviceFound = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D),
      appBar: AppBar(
        title: const Text("Conectar Brinquedo"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Área de Animação/Ícone
              Stack(
                alignment: Alignment.center,
                children: [
                  if (_isScanning)
                    ScaleTransition(
                      scale: Tween(begin: 1.0, end: 1.5).animate(_animationController),
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black.withOpacity(0.2),
                        ),
                      ),
                    ),
                  Container(
                    width: 100,
                    height: 100,
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _deviceFound ? Icons.bluetooth_connected : Icons.bluetooth,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),

              Text(
                _isScanning 
                    ? "Buscando Brinquedo..." 
                    : (_deviceFound ? "Dispositivo Encontrado!" : "Pronto para buscar"),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              
              const SizedBox(height: 10),
              
              const Text(
                "Certifique-se de que o TEA TOY está ligado",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),

              const SizedBox(height: 50),

              // Lista de dispositivos encontrados (Simulada)
              if (_deviceFound)
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.smart_toy, color: Colors.black),
                    title: const Text("ESP32 - TEA TOY #01"),
                    subtitle: const Text("Toque para parear"),
                    trailing: const Icon(Icons.link, color: Colors.black),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Conectado com sucesso!")),
                      );
                    },
                  ),
                ),

              const SizedBox(height: 40),

              // BOTÃO DE BUSCA
              if (!_isScanning)
                ElevatedButton(
                  onPressed: _startScan,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    _deviceFound ? "Buscar Novamente" : "Buscar Brinquedo",
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
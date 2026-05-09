import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScreenScanner extends StatefulWidget {
  const ScreenScanner({super.key});

  @override
  State<ScreenScanner> createState() => _ScreenScannerState();
}

class _ScreenScannerState extends State<ScreenScanner> {
  final MobileScannerController controller = MobileScannerController();
  bool _ehFlashAtivo = false;

  @override
  void dispose() {
    controller.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF6750A4), // Roxo da sua imagem
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Escaneie o QR Code",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          // ÍCONE DE FLASH
          IconButton(
            icon: Icon(
              _ehFlashAtivo ? Icons.flash_on : Icons.flash_off,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _ehFlashAtivo = !_ehFlashAtivo;
              });
              controller.toggleTorch(); 
            },
          ),
          // ÍCONE DE VIRAR A CÂMERA (Atualizado para o da imagem)
          IconButton(
            icon: const Icon(Icons.flip_camera_android, color: Colors.white), 
            onPressed: () {
              controller.switchCamera(); 
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // CAMADA DA CÂMERA
          MobileScanner(
            controller: controller,
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              if (barcodes.isNotEmpty) {
                // Retorna o código lido para a HomeScreen
                Navigator.pop(context, barcodes.first.rawValue);
              }
            },
          ),
          
          // CAMADA DO QUADRADO (OVERLAY)
          Positioned.fill(
            child: Container(
              decoration: ShapeDecoration(
                shape: QrScannerOverlayShape(
                  borderColor: Colors.white,
                  borderRadius: 30, 
                  borderWidth: 6, 
                  cutOutSize: 280, 
                ),
              ),
            ),
          ),

          // TEXTO INFERIOR
          const Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Text(
              "Posicione o código no quadrado",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                shadows: [Shadow(color: Colors.black, blurRadius: 4)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- DESENHO DO QUADRADO CENTRAL ---
class QrScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final double borderRadius;
  final double cutOutSize;

  QrScannerOverlayShape({
    this.borderColor = Colors.white,
    this.borderWidth = 6,
    this.borderRadius = 30,
    this.cutOutSize = 280,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()..addRect(rect);
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final width = rect.width;
    final height = rect.height;
    
    final cutOutRect = Rect.fromLTWH(
      width / 2 - cutOutSize / 2,
      height / 2 - cutOutSize / 2,
      cutOutSize,
      cutOutSize,
    );

    // Máscara escura ao redor
    final backgroundPaint = Paint()
      ..color = Colors.black.withOpacity(0.5) 
      ..style = PaintingStyle.fill;

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(rect),
        Path()..addRRect(RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius))),
      ),
      backgroundPaint,
    );

    // Desenho da borda branca
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth;

    canvas.drawRRect(
      RRect.fromRectAndRadius(cutOutRect, Radius.circular(borderRadius)),
      borderPaint,
    );
  }

  @override
  ShapeBorder scale(double t) {
    return QrScannerOverlayShape(
      borderColor: borderColor,
      borderWidth: borderWidth * t,
      borderRadius: borderRadius * t,
      cutOutSize: cutOutSize * t,
    );
  }
}
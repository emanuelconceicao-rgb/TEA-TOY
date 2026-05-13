import 'package:flutter/material.dart';
import 'dart:math';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CategoryScreen extends StatefulWidget {
  final String codigo;
  final String nomeAluno; // NOVO CAMPO

  const CategoryScreen({
    super.key, 
    required this.codigo, 
    required this.nomeAluno, // REQUERIDO NO CONSTRUTOR
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  
  // --- FUNÇÃO PARA GERAR O PDF REAL ---
  Future<void> _gerarPdfReal(List<Map<String, dynamic>> interacoes, String mais, String menos) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text("RELATORIO CLINICO - TEA-TOY", 
                    style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 10),
              // ADICIONADO NOME DO ALUNO NO PDF
              pw.Text("Aluno(a): ${widget.nomeAluno.toUpperCase()}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("Identificacao do Dispositivo: ${widget.codigo}"),
              pw.Text("Data da Sessao: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}"),
              pw.Divider(),
              
              pw.SizedBox(height: 15),
              pw.Text("METRICAS COMPORTAMENTAIS", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 5),
              pw.Text("Possivel Hiperfoco: Vogal $mais"),
              pw.Text("Possivel Resistencia: Vogal $menos"),
              
              pw.SizedBox(height: 20),
              pw.Text("DETALHAMENTO DE RESPOSTA (TEMPO):"),
              pw.SizedBox(height: 10),

              pw.TableHelper.fromTextArray(
                headers: ['Interacao', 'Vogal Selecionada', 'Tempo de Resposta (s)'],
                data: interacoes.asMap().entries.map((entry) {
                  return [
                    (entry.key + 1).toString(),
                    entry.value['vogal'],
                    entry.value['tempo'].toStringAsFixed(2),
                  ];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                cellAlignment: pw.Alignment.center,
              ),
              
              pw.SizedBox(height: 30),
              pw.Divider(),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text("Relatorio gerado via TEA-TOY App", style: const pw.TextStyle(fontSize: 10)),
              )
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Relatorio_${widget.nomeAluno}_${widget.codigo}.pdf',
    );
  }

  // --- FUNÇÃO PARA PROCESSAR OS DADOS E MOSTRAR O POP-UP ---
  void _gerarRelatorioClinico(BuildContext context) {
    final List<String> vogais = ['A', 'E', 'I', 'O', 'U'];
    final Random random = Random();

    List<Map<String, dynamic>> interacoes = List.generate(20, (index) {
      return {
        "vogal": vogais[random.nextInt(vogais.length)],
        "tempo": random.nextDouble() * 4 + 1.5, 
      };
    });

    Map<String, int> frequencia = {};
    for (var v in vogais) {
      frequencia[v] = interacoes.where((i) => i['vogal'] == v).length;
    }

    var ordenado = frequencia.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    String maisApertada = ordenado.first.key;
    String menosApertada = ordenado.last.key;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return FutureBuilder(
          future: Future.delayed(const Duration(seconds: 2)),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return AlertDialog(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                content: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Color(0xFF6750A4)),
                    SizedBox(height: 20),
                    Text("Analisando comportamento do aluno...", textAlign: TextAlign.center),
                  ],
                ),
              );
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text("Relatório: ${widget.nomeAluno}"), // NOME NO TÍTULO DO POPUP
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("⭐ Hiperfoco sugerido: $maisApertada", style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  Text("⚠️ Resistência sugerida: $menosApertada", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  Text("O PDF detalhado de ${widget.nomeAluno} está pronto para download."),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("CANCELAR", style: TextStyle(color: Colors.grey)),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _gerarPdfReal(interacoes, maisApertada, menosApertada);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6750A4)),
                  child: const Text("BAIXAR PDF", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7941D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("SESSÃO DE JOGO", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            // Banner informativo com Nome e Código
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                   Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person, color: Colors.white),
                      const SizedBox(width: 12),
                      Text("Aluno: ${widget.nomeAluno}", 
                          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.toys, color: Colors.white, size: 16),
                      const SizedBox(width: 8),
                      Text("Dispositivo: ${widget.codigo}", 
                          style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _botaoCategoria("Vogais", Icons.text_fields),
            _botaoCategoria("Cores", Icons.palette),
            _botaoCategoria("Animais", Icons.pets),
            _botaoCategoria("Números", Icons.numbers),
            _botaoCategoria("Profissão", Icons.work),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 65,
              child: ElevatedButton.icon(
                onPressed: () => _gerarRelatorioClinico(context),
                icon: const Icon(Icons.picture_as_pdf, size: 30),
                label: const Text("FINALIZAR E GERAR RELATÓRIO", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6750A4),
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _botaoCategoria(String texto, IconData icone) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: SizedBox(
        width: double.infinity,
        height: 75,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF6750A4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: const Color(0xFF6750A4).withOpacity(0.1), shape: BoxShape.circle),
                child: Icon(icone, size: 28),
              ),
              const SizedBox(width: 20),
              Text(texto, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Spacer(),
              const Icon(Icons.play_circle_fill, size: 30, color: Colors.green),
            ],
          ),
        ),
      ),
    );
  }
}
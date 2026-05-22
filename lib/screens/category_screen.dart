import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CategoryScreen extends StatefulWidget {
  final String codigo;
  final String nomeAluno;

  const CategoryScreen({
    super.key,
    required this.codigo,
    required this.nomeAluno,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  // CONFIGURAÇÃO DE REDE - IP RESIDENCIAL
  final String baseUrl = "http://192.168.0.16:3000/api";

  // 1. SINCRONIZAR TEMA (Envia sem acentos para o Spring Boot)
  Future<void> _enviarTemaParaBrinquedo(String tema) async {
    final url = Uri.parse('$baseUrl/config');
    
    // Normalização rigorosa: remove acentos e espaços
    String temaLimpo = tema.toLowerCase()
        .replaceAll(RegExp(r'[áàâã]'), 'a')
        .replaceAll(RegExp(r'[éèê]'), 'e')
        .replaceAll(RegExp(r'[íìî]'), 'i')
        .replaceAll(RegExp(r'[óòôõ]'), 'o')
        .replaceAll(RegExp(r'[úùû]'), 'u')
        .replaceAll(RegExp(r'[ç]'), 'c')
        .trim();

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'novo_tema': temaLimpo}),
      );
      
      if (!mounted) return;
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF6750A4),
            content: Text("Brinquedo configurado: ${tema.toUpperCase()}"),
          ),
        );
      }
    } catch (e) {
      debugPrint("Erro ao trocar tema: $e");
    }
  }

  // 2. BUSCAR DADOS E PROCESSAR HIPERFOCO
  Future<void> _gerarRelatorioClinico(BuildContext context) async {
  _mostrarLoading(context);

  try {
    final response = await http.get(Uri.parse('$baseUrl/reports'));
    if (!mounted) return;
    Navigator.pop(context);

    if (response.statusCode == 200) {
      List<dynamic> dadosBrutos = jsonDecode(response.body);
      
      if (dadosBrutos.isEmpty) {
        _mostrarAviso("Nenhuma interação registrada.");
        return;
      }

      // IMPORTANTE: Aqui limpamos qualquer lógica de "Botão 1, 2, 3"
      List<Map<String, dynamic>> listaProcessada = dadosBrutos.map((item) {
        // O campo 'tela' do seu Java vem como chave minúscula no JSON
        // O log da API provou que este campo contém "BOMBEIRO", "ELEFANTE", etc.
        String valorDaTela = item['tela']?.toString() ?? "NÃO ENVIADO";
        String temaAtivo = item['tema_ativo']?.toString() ?? "GERAL";

        return {
          "exibido": valorDaTela.toUpperCase(),
          "tema": temaAtivo.toUpperCase(),
        };
      }).toList();

      // CÁLCULO DE HIPERFOCO (Baseado apenas no texto da tela)
      Map<String, int> contagem = {};
      for (var i in listaProcessada) {
        String nome = i['exibido'];
        if (nome != "NÃO ENVIADO") {
          contagem[nome] = (contagem[nome] ?? 0) + 1;
        }
      }

      if (contagem.isEmpty) {
        _mostrarAviso("A API enviou dados, mas o campo 'tela' estava vazio.");
        return;
      }

      var ordenado = contagem.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Envia para o PDF
      _gerarPdf(listaProcessada, ordenado.first.key, ordenado.last.key);
    }
  } catch (e) {
    if (!mounted) return;
    Navigator.pop(context);
    _mostrarAviso("Erro ao processar dados: $e");
  }
}
  // 3. GERAÇÃO DO PDF (Visual Profissional)
  Future<void> _gerarPdf(List<Map<String, dynamic>> dados, String mais, String menos) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Text("RELATORIO COMPORTAMENTAL - TEA-TOY", 
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 18))
          ),
          pw.SizedBox(height: 10),
          pw.Text("PACIENTE: ${widget.nomeAluno.toUpperCase()}"),
          pw.Text("DISPOSITIVO: ${widget.codigo}"),
          pw.Text("DATA: ${DateTime.now().toString().substring(0, 19)}"),
          pw.Divider(thickness: 1.5),
          pw.SizedBox(height: 15),
          
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: const pw.BoxDecoration(color: PdfColors.grey200),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("ANÁLISE COMPORTAMENTAL", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 5),
                pw.Text("• Maior interesse (Hiperfoco): $mais"),
                pw.Text("• Menor engajamento: $menos"),
              ],
            ),
          ),

          pw.SizedBox(height: 20),
          pw.Text("DETALHAMENTO DAS INTERAÇÕES:"),
          pw.SizedBox(height: 10),

          pw.TableHelper.fromTextArray(
            headers: ['Nº', 'Item na Tela', 'Tema Ativo'],
            data: dados.asMap().entries.map((e) => [
              (e.key + 1).toString(),
              e.value['exibido'],
              e.value['tema']
            ]).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.deepPurple),
            cellAlignment: pw.Alignment.centerLeft,
            cellHeight: 25,
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // --- INTERFACE (WIDGETS) ---

  void _mostrarLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF6750A4)),
            SizedBox(height: 15),
            Text("Sincronizando com TEA-TOY..."),
          ],
        ),
      ),
    );
  }

  void _mostrarAviso(String msg) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Aviso"),
        content: Text(msg),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("OK"))],
      ),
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
            _buildInfoCard(),
            const SizedBox(height: 30),
            _buildCategoryButton("Vogais", Icons.text_fields),
            _buildCategoryButton("Cores", Icons.palette),
            _buildCategoryButton("Animais", Icons.pets),
            _buildCategoryButton("Números", Icons.numbers),
            _buildCategoryButton("Profissão", Icons.work),
            const SizedBox(height: 30),
            _buildFinalizeButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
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
              Text(widget.nomeAluno, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text("ID: ${widget.codigo}", style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(String texto, IconData icone) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: SizedBox(
        width: double.infinity,
        height: 70,
        child: ElevatedButton(
          onPressed: () => _enviarTemaParaBrinquedo(texto),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF6750A4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: Row(
            children: [
              Icon(icone, size: 28),
              const SizedBox(width: 20),
              Text(texto, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const Spacer(),
              const Icon(Icons.play_circle_fill, color: Colors.green),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFinalizeButton() {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton.icon(
        onPressed: () => _gerarRelatorioClinico(context),
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text("GERAR RELATÓRIO FINAL"),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6750A4),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 5,
        ),
      ),
    );
  }
}
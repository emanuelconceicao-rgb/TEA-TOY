import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManageStudentsScreen extends StatefulWidget {
  const ManageStudentsScreen({super.key});

  @override
  State<ManageStudentsScreen> createState() => _ManageStudentsScreenState();
}

class _ManageStudentsScreenState extends State<ManageStudentsScreen> {
  final String? uid = FirebaseAuth.instance.currentUser?.uid;

  // Lista de opções fixas para o Dropdown do Nível de Suporte do TEA
  final List<String> _niveisSuporte = [
    'Nível 1',
    'Nível 2',
    'Nível 3',
  ];

  // FUNÇÃO PARA EXIBIR O POP-UP E EDITAR TODAS AS INFORMAÇÕES DO ALUNO
  void _editarAluno(BuildContext context, String docId, Map<String, dynamic> dadosAtuais) {
    final TextEditingController nomeController = TextEditingController(text: dadosAtuais['nome'] ?? '');
    final TextEditingController idadeController = TextEditingController(text: dadosAtuais['idade']?.toString() ?? '');
    final TextEditingController obsController = TextEditingController(text: dadosAtuais['observacoes'] ?? '');

    // Captura o nível atual do banco. Se não bater com a lista ou for nulo, começa com o Nível 1
    String? nivelSelecionado = dadosAtuais['nivel'];
    if (!_niveisSuporte.contains(nivelSelecionado)) {
      nivelSelecionado = _niveisSuporte.first;
    }

    showDialog(
      context: context,
      builder: (context) {
        // Usamos StatefulBuilder para que o Dropdown consiga se atualizar visualmente dentro do Pop-up
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.edit, color: Color(0xFF6750A4)),
                  SizedBox(width: 10),
                  Text("Editar Informações", style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Campo Nome
                    TextField(
                      controller: nomeController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: "Nome do Aluno",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Campo Idade
                    TextField(
                      controller: idadeController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: "Idade",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // O DROPDOWN DO NÍVEL AQUI:
                    DropdownButtonFormField<String>(
                      value: nivelSelecionado,
                      decoration: InputDecoration(
                        labelText: "Nível de Suporte TEA",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      items: _niveisSuporte.map((String nivel) {
                        return DropdownMenuItem<String>(
                          value: nivel,
                          child: Text(nivel),
                        );
                      }).toList(),
                      onChanged: (String? novoValor) {
                        // Atualiza o estado interno do Pop-up ao selecionar
                        setDialogState(() {
                          nivelSelecionado = novoValor;
                        });
                      },
                    ),
                    const SizedBox(height: 15),

                    // Campo Observações
                    TextField(
                      controller: obsController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Observações / TEA",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancelar", style: TextStyle(color: Colors.black54)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6750A4),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    String novoNome = nomeController.text.trim();
                    String novaIdade = idadeController.text.trim();
                    String novaObs = obsController.text.trim();

                    if (novoNome.isNotEmpty) {
                      // O valor escolhido no dropdown entra aqui e salva perfeitamente no Firestore
                      await FirebaseFirestore.instance
                          .collection('alunos')
                          .doc(docId)
                          .update({
                        'nome': novoNome,
                        'idade': novaIdade,
                        'nivel': nivelSelecionado, // Salva o texto escolhido no Banco
                        'observacoes': novaObs,
                      });

                      if (!mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Cadastro atualizado com sucesso!"), backgroundColor: Colors.green),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("O nome não pode ficar vazio."), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text("Salvar", style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // FUNÇÃO PARA CONFIRMAR E EXCLUIR O ALUNO
  void _confirmarExclusao(BuildContext context, String docId, String nomeAluno) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red),
            SizedBox(width: 10),
            Text("Remover Aluno"),
          ],
        ),
        content: Text("Deseja realmente excluir o cadastro de $nomeAluno?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Não")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await FirebaseFirestore.instance.collection('alunos').doc(docId).delete();
              if (!mounted) return;
              Navigator.pop(context);
            },
            child: const Text("Sim, Remover", style: TextStyle(color: Colors.white)),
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
        title: const Text("MEUS ALUNOS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('alunos')
            .where('userId', isEqualTo: uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.white));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("Nenhum aluno cadastrado.", style: TextStyle(color: Colors.white, fontSize: 18)),
            );
          }

          var lista = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: lista.length,
            itemBuilder: (context, index) {
              var alunoSnapshot = lista[index];
              String docId = alunoSnapshot.id;

              Map<String, dynamic> dadosAluno = alunoSnapshot.data() as Map<String, dynamic>;
              String nome = dadosAluno['nome'] ?? 'Sem nome';
              String idade = dadosAluno['idade'] != null ? "${dadosAluno['idade']} anos" : "Idade não informada";
              String nivel = dadosAluno['nivel'] ?? 'Nível não informado';

              return Container(
                margin: const EdgeInsets.only(bottom: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFF7941D),
                    child: Icon(Icons.person, color: Colors.white),
                  ),
                  title: Text(nome, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("$idade • $nivel", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, color: Colors.blue),
                        onPressed: () => _editarAluno(context, docId, dadosAluno),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => _confirmarExclusao(context, docId, nome),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'cadastro_aluno.dart';
import 'screens/lista_alunos.dart';
import 'agendar_aula.dart';
import 'screens/login_screen.dart'; // Certifique-se que este caminho está correto

class TelaInicio extends StatelessWidget {
  const TelaInicio({super.key});

  // --- LISTA DE HABILIDADES ---
  final List<String> habilidadesMestre = const [
    "Embreagem", "Baliza", "Retrovisores", "Marchas", "Conversões", "Sinalização"
  ];

  // --- FUNÇÃO PARA AVALIAR COM CARINHAS ---
  void _abrirAvaliacaoCarinhas(BuildContext context, String aulaId, Map<String, dynamic> avaliacoes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Container(
            padding: const EdgeInsets.all(20),
            height: MediaQuery.of(context).size.height * 0.7,
            child: Column(
              children: [
                const Text("Avaliação da Aula", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const Divider(),
                Expanded(
                  child: ListView(
                    children: habilidadesMestre.map((h) {
                      int nivelAtual = avaliacoes[h] ?? 0;
                      return ListTile(
                        title: Text(h),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _botaoEmoji(1, "😠", nivelAtual, (n) => _salvarNota(aulaId, h, n, avaliacoes, setModalState)),
                            _botaoEmoji(2, "😐", nivelAtual, (n) => _salvarNota(aulaId, h, n, avaliacoes, setModalState)),
                            _botaoEmoji(3, "😊", nivelAtual, (n) => _salvarNota(aulaId, h, n, avaliacoes, setModalState)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
                  child: const Text("SALVAR AVALIAÇÃO"),
                )
              ],
            ),
          );
        });
      },
    );
  }

  Widget _botaoEmoji(int nivel, String emoji, int nivelAtual, Function(int) onSelect) {
    bool selecionado = nivel == nivelAtual;
    return GestureDetector(
      onTap: () => onSelect(nivel),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selecionado ? Colors.blue.withOpacity(0.2) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      ),
    );
  }

  void _salvarNota(String aulaId, String hab, int nota, Map<String, dynamic> avaliacoes, StateSetter setState) async {
    avaliacoes[hab] = nota;
    await FirebaseFirestore.instance.collection('agendamentos').doc(aulaId).set({
      'avaliacoes': avaliacoes,
    }, SetOptions(merge: true));
    setState(() {});
  }

  // --- OPÇÕES AO CLICAR NA AULA ---
  void _mostrarOpcoesAula(BuildContext context, DocumentSnapshot aulaDoc) {
    var dados = aulaDoc.data() as Map<String, dynamic>;
    Map<String, dynamic> avaliacoes = dados.containsKey('avaliacoes') ? dados['avaliacoes'] : {};

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.star, color: Colors.orange),
              title: const Text("Avaliar Desempenho (Carinhas)"),
              onTap: () {
                Navigator.pop(context);
                _abrirAvaliacaoCarinhas(context, aulaDoc.id, avaliacoes);
              },
            ),
            ListTile(
              leading: const Icon(Icons.check_circle, color: Colors.green),
              title: const Text("Confirmar Presença"),
              onTap: () {
                FirebaseFirestore.instance.collection('agendamentos').doc(aulaDoc.id).update({'status': 'confirmada'});
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.cancel, color: Colors.red),
              title: const Text("Cancelar Aula"),
              onTap: () {
                FirebaseFirestore.instance.collection('agendamentos').doc(aulaDoc.id).update({'status': 'cancelada'});
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    DateTime agora = DateTime.now();
    DateTime inicioDoDia = DateTime(agora.year, agora.month, agora.day, 0, 0, 0);
    DateTime fimDoDia = DateTime(agora.year, agora.month, agora.day, 23, 59, 59);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Painel do Instrutor"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.redAccent),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Suas aulas de hoje:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            
            // Botões de Ação
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _botaoIcone(context, "Alunos", Icons.people, Colors.orange, ListaAlunos()),
                _botaoIcone(context, "Agenda", Icons.calendar_month, Colors.purple, const AgendarAula()),
                _botaoIcone(context, "Novo Aluno", Icons.person_add, Colors.blue, const CadastroAluno()),
              ],
            ),
            
            const SizedBox(height: 25),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('agendamentos')
                    .where('instrutorId', isEqualTo: uid)
                    .where('dataHora', isGreaterThanOrEqualTo: inicioDoDia)
                    .where('dataHora', isLessThanOrEqualTo: fimDoDia)
                    .orderBy('dataHora')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                  var aulas = snapshot.data!.docs;

                  if (aulas.isEmpty) return const Center(child: Text("Nenhuma aula para hoje."));

                  return ListView.builder(
                    itemCount: aulas.length,
                    itemBuilder: (context, index) {
                      var aula = aulas[index];
                      DateTime dt = (aula['dataHora'] as Timestamp).toDate();
                      String hora = "${dt.hour}:${dt.minute.toString().padLeft(2, '0')}";
                      String status = aula['status'] ?? 'agendada';

                      return Card(
                        child: ListTile(
                          onTap: () => _mostrarOpcoesAula(context, aula),
                          leading: Text(hora, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          title: Text(aula['alunoNome']),
                          subtitle: Text("Status: ${status.toUpperCase()}"),
                          trailing: Icon(
                            Icons.circle, 
                            color: status == 'confirmada' ? Colors.green : (status == 'cancelada' ? Colors.red : Colors.blue),
                            size: 12,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botaoIcone(BuildContext context, String label, IconData icone, Color cor, Widget tela) {
    return Column(
      children: [
        FloatingActionButton(
          heroTag: label,
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => tela)),
          backgroundColor: cor,
          child: Icon(icone, color: Colors.white),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
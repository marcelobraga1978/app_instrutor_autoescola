import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fl_chart/fl_chart.dart';

class ListaAlunos extends StatelessWidget {
  ListaAlunos({super.key}); // Removido o const aqui

  final List<String> habilidadesMestre = const [
    "Embreagem", "Baliza", "Retrovisores", "Marchas", "Conversões", "Sinalização"
  ];

  void _abrirGraficoEvolucao(BuildContext context, List<QueryDocumentSnapshot> aulas) {
    Map<String, List<int>> notasPorHab = {};
    for (var h in habilidadesMestre) { notasPorHab[h] = []; }

    for (var aula in aulas) {
      var data = aula.data() as Map<String, dynamic>;
      Map<String, dynamic> avs = data.containsKey('avaliacoes') ? data['avaliacoes'] : {};
      avs.forEach((hab, nota) {
        if (notasPorHab.containsKey(hab)) notasPorHab[hab]!.add(nota as int);
      });
    }

    List<RadarEntry> dadosGrafico = [];
    for (var h in habilidadesMestre) {
      double media = 0;
      if (notasPorHab[h]!.isNotEmpty) {
        media = notasPorHab[h]!.reduce((a, b) => a + b) / notasPorHab[h]!.length;
      }
      dadosGrafico.add(RadarEntry(value: media));
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Evolução do Aluno"),
        content: SizedBox(
          height: 300,
          width: 300,
          child: RadarChart(
            RadarChartData(
              dataSets: [
                RadarDataSet(
                  fillColor: Colors.blue.withOpacity(0.4),
                  borderColor: Colors.blue,
                  entryRadius: 3,
                  dataEntries: dadosGrafico,
                ),
              ],
              radarShape: RadarShape.circle,
              getTitle: (index, angle) => RadarChartTitle(text: habilidadesMestre[index]),
              tickCount: 3,
              gridBorderData: const BorderSide(color: Colors.black12),
            ),
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text("Fechar"))],
      ),
    );
  }

  void _avaliarHabilidade(BuildContext context, String aulaId, Map<String, dynamic> avaliacoes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(builder: (context, setModalState) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            children: [
              const Text("Avaliação com Emojis", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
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
            ],
          ),
        );
      }),
    );
  }

  Widget _botaoEmoji(int nivel, String emoji, int nivelAtual, Function(int) onSelect) {
    return GestureDetector(
      onTap: () => onSelect(nivel),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: nivel == nivelAtual ? Colors.blue.withOpacity(0.2) : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      ),
    );
  }

  void _salvarNota(String aulaId, String hab, int nota, Map<String, dynamic> avaliacoes, StateSetter setState) async {
    avaliacoes[hab] = nota;
    await FirebaseFirestore.instance.collection('agendamentos').doc(aulaId).set({'avaliacoes': avaliacoes}, SetOptions(merge: true));
    setState(() {});
  }

  void _mostrarAulasDoAluno(BuildContext context, String alunoId, String nomeAluno) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        height: MediaQuery.of(context).size.height * 0.8,
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('agendamentos').where('alunoId', isEqualTo: alunoId).orderBy('dataHora', descending: true).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const CircularProgressIndicator();
            var aulas = snapshot.data!.docs;
            return Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(nomeAluno, style: const TextStyle(fontWeight: FontWeight.bold)),
                    IconButton(icon: const Icon(Icons.analytics), onPressed: () => _abrirGraficoEvolucao(context, aulas)),
                  ],
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: aulas.length,
                    itemBuilder: (context, index) {
                      var aula = aulas[index];
                      var data = aula.data() as Map<String, dynamic>;
                      Map<String, dynamic> avs = data.containsKey('avaliacoes') ? data['avaliacoes'] : {};
                      return ListTile(
                        title: Text("Aula ${aulas.length - index}"),
                        subtitle: Text(avs.isEmpty ? "Pendente" : "Avaliada"),
                        onTap: () => _avaliarHabilidade(context, aula.id, avs),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Meus Alunos")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('alunos').where('instrutorId', isEqualTo: FirebaseAuth.instance.currentUser?.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var aluno = snapshot.data!.docs[index];
              return ListTile(
                title: Text(aluno['nome']),
                onTap: () => _mostrarAulasDoAluno(context, aluno.id, aluno['nome']),
              );
            },
          );
        },
      ),
    );
  }
}
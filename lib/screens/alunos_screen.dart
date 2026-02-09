import 'package:flutter/material.dart';
import '../models/aluno_model.dart';
import '../services/firebase_service.dart';
import 'cadastro_aluno_screen.dart';

class AlunosScreen extends StatelessWidget {
  const AlunosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseService service = FirebaseService();

    return Scaffold(
      body: StreamBuilder<List<Aluno>>(
        stream: service.listarAlunos(), // "Escutando" o banco de dados
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: Text("Erro ao carregar"));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final alunos = snapshot.data!;

          return ListView.builder(
            itemCount: alunos.length,
            itemBuilder: (context, index) {
              final aluno = alunos[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(aluno.nome),
                subtitle: Text("CNH: ${aluno.categoria}"),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final novoAluno = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CadastroAlunoScreen()),
          );
          if (novoAluno != null) {
            await service.adicionarAluno(novoAluno);
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/aluno_model.dart';
import '../models/aula_model.dart';

class FirebaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- SEÇÃO DE ALUNOS ---

  // Salvar novo aluno
  Future<void> adicionarAluno(Aluno aluno) async {
    await _db.collection('alunos').add(aluno.toMap());
  }

  // Listar alunos (em tempo real)
  Stream<List<Aluno>> listarAlunos() {
    return _db.collection('alunos').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Aluno(
          id: doc.id,
          nome: doc['nome'],
          categoria: doc['categoria'],
          aulasConcluidas: doc['aulasConcluidas'],
          telefone: doc['telefone'],
        );
      }).toList();
    });
  }

  // --- SEÇÃO DE AULAS ---

  // Agendar uma aula
  Future<void> agendarAula(Aula aula) async {
    await _db.collection('aulas').add({
      'alunoNome': aula.alunoNome,
      'data': aula.data.toIso8601String(), // Datas precisam ser enviadas como texto ou Timestamp
      'horario': aula.horario,
    });
  }

  // Listar aulas de um dia específico
  Stream<List<Aula>> listarAulasPorDia(DateTime data) {
    // Formata a data para comparar apenas o dia, mês e ano
    String dataBusca = data.toIso8601String().substring(0, 10);
    
    return _db.collection('aulas').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Aula(
                alunoNome: doc['alunoNome'],
                data: DateTime.parse(doc['data']),
                horario: doc['horario'],
              ))
          .where((aula) => aula.data.toIso8601String().startsWith(dataBusca))
          .toList();
    });
  }
}
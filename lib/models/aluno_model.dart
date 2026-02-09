class Aluno {
  final String? id; // O Firebase gera um ID único
  final String nome;
  final String categoria;
  final int aulasConcluidas;
  final String telefone;

  Aluno({
    this.id,
    required this.nome,
    required this.categoria,
    required this.aulasConcluidas,
    required this.telefone,
  });

  // Transforma o Aluno em um formato que o Firebase aceita (JSON/Map)
  Map<String, dynamic> toMap() {
    return {
      'nome': nome,
      'categoria': categoria,
      'aulasConcluidas': aulasConcluidas,
      'telefone': telefone,
    };
  }
}
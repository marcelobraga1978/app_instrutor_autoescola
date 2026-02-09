import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- ADICIONE ESTA LINHA

class CadastroAluno extends StatefulWidget {
  const CadastroAluno({super.key});

  @override
  State<CadastroAluno> createState() => _CadastroAlunoState();
}

class _CadastroAlunoState extends State<CadastroAluno> {
  // Controles para ler o que você digita
  final TextEditingController _nomeController = TextEditingController();
  final TextEditingController _telefoneController = TextEditingController();
  String _categoriaSelecionada = 'B'; // Valor padrão

  void _salvarNoFirebase() async {
  // Pega o ID do instrutor logado agora
  String? instrutorId = FirebaseAuth.instance.currentUser?.uid;

  if (instrutorId == null) return; // Segurança: se não estiver logado, não salva

  try {
    await FirebaseFirestore.instance.collection('alunos').add({
      'nome': _nomeController.text,
      'telefone': _telefoneController.text,
      'categoria': _categoriaSelecionada,
      'dataCadastro': DateTime.now(),
      'instrutorId': instrutorId, // <--- O VÍNCULO ESTÁ AQUI!
    });
    // ... restante do código de sucesso

      // 3. Limpa os campos e avisa que deu certo
      _nomeController.clear();
      _telefoneController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Aluno cadastrado com sucesso!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Erro ao salvar: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Novo Aluno - Instrutor")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _nomeController,
              decoration: const InputDecoration(labelText: "Nome do Aluno"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _telefoneController,
              decoration: const InputDecoration(labelText: "Telefone"),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: _categoriaSelecionada,
              decoration: const InputDecoration(labelText: "Categoria Pretendida"),
              items: ['A', 'B', 'A+B', 'D', 'E'].map((cat) {
                return DropdownMenuItem(value: cat, child: Text("Categoria $cat"));
              }).toList(),
              onChanged: (valor) {
                setState(() => _categoriaSelecionada = valor!);
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _salvarNoFirebase,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: const Text("CADASTRAR ALUNO"),
            ),
          ],
        ),
      ),
    );
  }
}
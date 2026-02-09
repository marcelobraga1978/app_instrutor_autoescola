import 'package:flutter/material.dart';
import '../models/aluno_model.dart';

class CadastroAlunoScreen extends StatefulWidget {
  const CadastroAlunoScreen({super.key});

  @override
  State<CadastroAlunoScreen> createState() => _CadastroAlunoScreenState();
}

class _CadastroAlunoScreenState extends State<CadastroAlunoScreen> {
  // Uma chave global para validar o formulário
  final _formKey = GlobalKey<FormState>();
  
  // Controladores para os campos de texto
  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();
  String _categoriaSelecionada = 'B'; // Valor padrão

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Novo Aluno"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // Vincula o formulário à chave de validação
          child: ListView(
            children: [
              // Campo Nome
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: "Nome Completo",
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Digite o nome do aluno";
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Campo Telefone
              TextFormField(
                controller: _telefoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Telefone / WhatsApp",
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return "Digite o telefone";
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Seleção de Categoria (A, B, A+B)
              const Text("Categoria da CNH", style: TextStyle(fontWeight: FontWeight.bold)),
              DropdownButtonFormField<String>(
                value: _categoriaSelecionada,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: ['A', 'B', 'A+B'].map((cat) {
                  return DropdownMenuItem(value: cat, child: Text("Categoria $cat"));
                }).toList(),
                onChanged: (novoValor) {
                  setState(() {
                    _categoriaSelecionada = novoValor!;
                  });
                },
              ),
              const SizedBox(height: 40),

              // Botão Salvar
              ElevatedButton(
                onPressed: () {
                  // Se o formulário for válido, "salvamos"
                  if (_formKey.currentState!.validate()) {
                    // Criamos o objeto aluno com o que foi digitado
                    final novoAluno = Aluno(
                      nome: _nomeController.text,
                      telefone: _telefoneController.text,
                      categoria: _categoriaSelecionada,
                      aulasConcluidas: 0,
                    );

                    // Por enquanto, apenas voltamos para a tela anterior
                    // passando o novo aluno como resultado
                    Navigator.pop(context, novoAluno);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: const Text("SALVAR ALUNO", style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
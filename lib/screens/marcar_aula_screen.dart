import 'package:flutter/material.dart';
import '../models/aluno_model.dart';
import '../models/aula_model.dart';

class MarcarAulaScreen extends StatefulWidget {
  // Precisamos receber a lista de alunos cadastrados para poder escolher um
  final List<Aluno> alunosCadastrados;

  const MarcarAulaScreen({super.key, required this.alunosCadastrados});

  @override
  State<MarcarAulaScreen> createState() => _MarcarAulaScreenState();
}

class _MarcarAulaScreenState extends State<MarcarAulaScreen> {
  Aluno? _alunoSelecionado;
  DateTime _dataSelecionada = DateTime.now();
  TimeOfDay _horaSelecionada = TimeOfDay.now();

  // Função para abrir o relógio do sistema
  Future<void> _selecionarHora(BuildContext context) async {
    final TimeOfDay? novoHorario = await showTimePicker(
      context: context,
      initialTime: _horaSelecionada,
    );
    if (novoHorario != null) {
      setState(() {
        _horaSelecionada = novoHorario;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agendar Aula")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Selecione o Aluno:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            
            // Substitua o Dropdown antigo por este aqui:
DropdownButtonFormField<Aluno>(
  value: _alunoSelecionado,
  hint: const Text("Escolha um aluno"),
  decoration: const InputDecoration(
    border: OutlineInputBorder(),
    prefixIcon: Icon(Icons.person),
    labelText: "Aluno",
  ),
  // Aqui mapeamos a lista de alunos para itens do menu
  items: widget.alunosCadastrados.map((Aluno aluno) {
    return DropdownMenuItem<Aluno>(
      value: aluno,
      child: Text(aluno.nome),
    );
  }).toList(),
  onChanged: (Aluno? novoValor) {
    setState(() {
      _alunoSelecionado = novoValor;
    });
  },
),

            const SizedBox(height: 20),
            const Text("Horário da Aula:", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            // Botão que abre o seletor de hora
            OutlinedButton.icon(
              onPressed: () => _selecionarHora(context),
              icon: const Icon(Icons.access_time),
              label: Text("Hora: ${_horaSelecionada.format(context)}"),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(15)),
            ),

            const Spacer(),

            ElevatedButton(
              onPressed: () {
                if (_alunoSelecionado != null) {
                  // Criamos o objeto aula
                  final novaAula = Aula(
                    alunoNome: _alunoSelecionado!.nome,
                    data: _dataSelecionada,
                    horario: _horaSelecionada.format(context),
                  );
                  Navigator.pop(context, novaAula);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text("CONFIRMAR AGENDAMENTO"),
            ),
          ],
        ),
      ),
    );
  }
}
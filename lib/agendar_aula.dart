import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AgendarAula extends StatefulWidget {
  const AgendarAula({super.key});

  @override
  State<AgendarAula> createState() => _AgendarAulaState();
}

class _AgendarAulaState extends State<AgendarAula> {
  DateTime _dataSelecionada = DateTime.now();
  TimeOfDay _horaSelecionada = TimeOfDay.now();
  String? _alunoSelecionadoId;
  String? _alunoNome;
  bool _salvando = false;

  void _salvarAgendamento() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || _alunoSelecionadoId == null) return;

    setState(() => _salvando = true);

    final dataCompleta = DateTime(
      _dataSelecionada.year,
      _dataSelecionada.month,
      _dataSelecionada.day,
      _horaSelecionada.hour,
      _horaSelecionada.minute,
    );

    try {
      await FirebaseFirestore.instance.collection('agendamentos').add({
        'instrutorId': uid,
        'alunoId': _alunoSelecionadoId,
        'alunoNome': _alunoNome,
        'dataHora': dataCompleta,
        'status': 'agendada', // <--- ALTERADO: Agora começa sempre como agendada
        'valor': 0.0, // Campo pronto para o financeiro que faremos depois
        'habilidades': [], // Adicione esta linha dentro do map de salvamento
      });

      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Aula agendada com sucesso!"), backgroundColor: Colors.blue),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erro ao salvar: $e")),
      );
    } finally {
      setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Novo Agendamento")),
      body: SingleChildScrollView( // Ajuste para tablets e teclados
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Selecione os detalhes:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Seleção de Aluno
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('alunos')
                  .where('instrutorId', isEqualTo: uid)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var docs = snapshot.data!.docs;
                if (docs.isEmpty) return const Text("Cadastre um aluno primeiro.");
                
                return DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: "Aluno",
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  items: docs.map((d) => DropdownMenuItem(
                    value: d.id,
                    child: Text(d['nome']),
                  )).toList(),
                  onChanged: (val) {
                    setState(() {
                      _alunoSelecionadoId = val;
                      _alunoNome = docs.firstWhere((d) => d.id == val)['nome'];
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 20),
            
            // Seleção de Data
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.blue),
                title: Text("Data: ${_dataSelecionada.day}/${_dataSelecionada.month}/${_dataSelecionada.year}"),
                trailing: const Icon(Icons.edit, size: 18),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _dataSelecionada,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) setState(() => _dataSelecionada = picked);
                },
              ),
            ),

            // Seleção de Hora
            Card(
              child: ListTile(
                leading: const Icon(Icons.access_time, color: Colors.blue),
                title: Text("Hora: ${_horaSelecionada.format(context)}"),
                trailing: const Icon(Icons.edit, size: 18),
                onTap: () async {
                  TimeOfDay? picked = await showTimePicker(
                    context: context,
                    initialTime: _horaSelecionada,
                  );
                  if (picked != null) setState(() => _horaSelecionada = picked);
                },
              ),
            ),

            const SizedBox(height: 40),

            _salvando 
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  onPressed: _alunoSelecionadoId == null ? null : _salvarAgendamento,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                  ),
                  child: const Text("CONFIRMAR AGENDAMENTO", style: TextStyle(fontSize: 16)),
                )
          ],
        ),
      ),
    );
  }
}
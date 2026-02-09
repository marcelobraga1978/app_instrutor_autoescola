import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/aula_model.dart';
import 'marcar_aula_screen.dart';
import '../models/aluno_model.dart';

class AgendaScreen extends StatefulWidget {
  const AgendaScreen({super.key});

  @override
  State<AgendaScreen> createState() => _AgendaScreenState();
}

class _AgendaScreenState extends State<AgendaScreen> {
  CalendarFormat _formatoCalendario = CalendarFormat.twoWeeks; // Mostra 2 semanas para poupar espaço
  DateTime _diaFocado = DateTime.now();
  DateTime? _diaSelecionado;

  // Lista fictícia de aulas para teste
  final List<Aula> _todasAsAulas = [
    Aula(alunoNome: "João Silva", data: DateTime.now(), horario: "08:00"),
    Aula(alunoNome: "Maria Oliveira", data: DateTime.now(), horario: "10:30"),
  ];

  @override
  void initState() {
    super.initState();
    _diaSelecionado = _diaFocado;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _diaFocado,
            calendarFormat: _formatoCalendario,
            selectedDayPredicate: (day) => isSameDay(_diaSelecionado, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _diaSelecionado = selectedDay;
                _diaFocado = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _formatoCalendario = format;
              });
            },
            headerStyle: const HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonShowsNext: false,
            ),
            calendarStyle: const CalendarStyle(
              todayDecoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
              selectedDecoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
            ),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("Aulas do Dia", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _todasAsAulas.length,
              itemBuilder: (context, index) {
                final aula = _todasAsAulas[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: const Icon(Icons.access_time, color: Colors.blue),
                    title: Text(aula.alunoNome),
                    subtitle: Text("Horário: ${aula.horario}"),
                    trailing: const Icon(Icons.more_vert),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
  // Simulando uma lista de alunos (no futuro virá do banco de dados)
  List<Aluno> listaTemporaria = [
    Aluno(nome: "João Silva", categoria: "B", aulasConcluidas: 5, telefone: "123"),
    Aluno(nome: "Maria Oliveira", categoria: "A", aulasConcluidas: 2, telefone: "456"),
  ];

  final Aula? resultado = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => MarcarAulaScreen(alunosCadastrados: listaTemporaria),
    ),
  );

  if (resultado != null) {
    setState(() {
      _todasAsAulas.add(resultado); // Adiciona a aula na lista da agenda!
    });
  }
},
        child: const Icon(Icons.add_alarm),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'alunos_screen.dart';
import 'agenda_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceAtual = 0; // Controla qual aba está selecionada

 // Procure a lista final List<Widget> _telas e mude para:
final List<Widget> _telas = [
  const CentroDashboard(),
  const AgendaScreen(), // <-- Mudamos aqui!
  const AlunosScreen(),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AutoEscola Pro"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.notifications)),
        ],
      ),
      body: _telas[_indiceAtual],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceAtual,
        onTap: (index) {
          setState(() {
            _indiceAtual = index; // Muda a tela ao clicar
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Início"),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: "Agenda"),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: "Alunos"),
        ],
      ),
    );
  }
}

// Widget interno para o conteúdo da Dashboard
class CentroDashboard extends StatelessWidget {
  const CentroDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Olá, Instrutor!",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          
          // Cartões de Resumo
          Row(
            children: [
              _criarCardResumo("Aulas Hoje", "8", Colors.blue),
              const SizedBox(width: 10),
              _criarCardResumo("Alunos Ativos", "24", Colors.green),
            ],
          ),
          
          const SizedBox(height: 30),
          const Text(
            "Próxima Aula",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          
          // Card da Próxima Aula
          Card(
            elevation: 4,
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: const Text("João Silva - Categoria B"),
              subtitle: const Text("Horário: 14:30 - Circuito de Rua"),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }

  // Função para criar os cartões coloridos lá de cima
  Widget _criarCardResumo(String titulo, String valor, Color cor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: cor),
        ),
        child: Column(
          children: [
            Text(titulo, style: TextStyle(color: cor, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(valor, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: cor)),
          ],
        ),
      ),
    );
  }
}
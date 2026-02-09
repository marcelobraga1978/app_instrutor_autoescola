import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Adicionado para o login real
import '../tela_inicio.dart'; // Importa a tela com os botões que criamos

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  bool _carregando = false;

  // Função para Autenticar (Login ou Criar Conta)
  Future<void> _autenticar(bool criarConta) async {
  // Verifica se os campos não estão vazios antes de tentar
  if (_emailController.text.isEmpty || _senhaController.text.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Preencha e-mail e senha!")),
    );
    return;
  }

  setState(() => _carregando = true);
  
  try {
    if (criarConta) {
      // Tenta criar um novo Instrutor
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _senhaController.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Conta criada com sucesso!"), backgroundColor: Colors.green),
      );
    } else {
      // Tenta fazer login
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _senhaController.text.trim(),
      );
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const TelaInicio()),
    );
  } on FirebaseAuthException catch (e) {
    // Aqui capturamos os erros específicos do Firebase
    String mensagemErro = "Ocorreu um erro inesperado.";
    
    if (e.code == 'weak-password') {
      mensagemErro = "A senha é muito fraca (mínimo 6 caracteres).";
    } else if (e.code == 'email-already-in-use') {
      mensagemErro = "Este e-mail já está cadastrado.";
    } else if (e.code == 'invalid-email') {
      mensagemErro = "O formato do e-mail é inválido.";
    } else if (e.code == 'user-not-found') {
      mensagemErro = "Usuário não encontrado.";
    } else if (e.code == 'wrong-password') {
      mensagemErro = "Senha incorreta.";
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagemErro), backgroundColor: Colors.red),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erro: $e")),
    );
  } finally {
    setState(() => _carregando = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.directions_car_filled, size: 80, color: Colors.blue),
            const SizedBox(height: 20),
            const Text(
              "Instrutor Autônomo",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 40),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _senhaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 30),
            
            if (_carregando) 
              const Center(child: CircularProgressIndicator())
            else ...[
              ElevatedButton(
                onPressed: () => _autenticar(false), // Tenta entrar
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text("ENTRAR", style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => _autenticar(true), // Cria conta nova
                child: const Text("Não tem conta? Cadastre-se aqui"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
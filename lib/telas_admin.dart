import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

export 'telas_extra.dart';
export 'tela_dashboard.dart';
export 'tela_pix.dart';

const String kAdminEmail = "charley_lucas@hotmail.com";
String kSessaoAtualDispositivo = "";

class LoginCodigoScreen extends StatefulWidget {
  @override
  State<LoginCodigoScreen> createState() => _LoginCodigoScreenState();
}

class _LoginCodigoScreenState extends State<LoginCodigoScreen> {
  final emailCtrl = TextEditingController();
  final senhaCtrl = TextEditingController();
  final codigoCtrl = TextEditingController();
  bool codigoEnviado = false;
  String codigoGerado = '';
  bool carregando = false;

  void gerarCodigo() {
    if (emailCtrl.text.trim().isEmpty || senhaCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Informe e-mail e senha de 6 digitos.')));
      return;
    }
    codigoGerado = (100000 + Random().nextInt(900000)).toString();
    setState(() => codigoEnviado = true);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, duration: Duration(seconds: 15), content: Text('Codigo SineGo: $codigoGerado')));
  }

  Future<void> validarEEntrar() async {
    if (codigoCtrl.text.trim() != codigoGerado) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Codigo incorreto!')));
      return;
    }
    setState(() => carregando = true);
    try {
      final email = emailCtrl.text.trim();
      final senha = senhaCtrl.text.trim();
      UserCredential cred;
      try {
        cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: senha);
      } catch (e) {
        cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: senha);
      }
      final uid = cred.user!.uid;
      final novaSessao = '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
      kSessaoAtualDispositivo = novaSessao;

      final docRef = FirebaseFirestore.instance.collection('usuarios').doc(uid);
      final snap = await docRef.get();
      if (!snap.exists) {
        final isAdmin = email.toLowerCase() == kAdminEmail.toLowerCase();
        await docRef.set({
          'uid': uid,
          'email': email,
          'role': isAdmin ? 'admin' : 'cliente',
          'status': isAdmin ? 'vitalicio' : 'teste',
          'nivel_plano': 'essencial',
          'plano_atual': isAdmin ? 'Administrador' : '7 Dias Gratis (1 Tela)',
          'valor_pago': 0.0,
          'session_id': novaSessao,
          'expira_em': Timestamp.fromDate(DateTime.now().add(Duration(days: 7))),
        });
      } else {
        await docRef.update({'session_id': novaSessao});
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Entrar no SineGo')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('7 Dias Gratis • 1 Aparelho por vez', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'E-mail')),
          TextField(controller: senhaCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Senha (6+ digitos)')),
          SizedBox(height: 16),
          if (!codigoEnviado)
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)), onPressed: gerarCodigo, child: Text('Enviar Codigo'))
          else ...[
            TextField(controller: codigoCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Codigo de 6 digitos')),
            SizedBox(height: 12),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: carregando ? null : validarEEntrar, child: Text('Confirmar e Entrar')),
          ],
        ]),
      ),
    );
  }
}

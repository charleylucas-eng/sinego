import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'tela_pix.dart';

export 'telas_extra.dart';
export 'tela_dashboard.dart';
export 'tela_pix.dart';

const String kAdminEmail = "charley_lucas@hotmail.com";
String kSessaoAtualDispositivo = "";

class LoginCodigoScreen extends StatefulWidget {
  final bool irDiretoParaPix;
  LoginCodigoScreen({this.irDiretoParaPix = true});

  @override
  State<LoginCodigoScreen> createState() => _LoginCodigoScreenState();
}

class _LoginCodigoScreenState extends State<LoginCodigoScreen> {
  final contatoCtrl = TextEditingController();
  final senhaCtrl = TextEditingController();
  final codigoCtrl = TextEditingController();
  bool codigoEnviado = false;
  String codigoGerado = '';
  bool carregando = false;

  void gerarCodigo() {
    if (contatoCtrl.text.trim().isEmpty || senhaCtrl.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Informe seu e-mail ou celular e senha de 6+ digitos.')));
      return;
    }
    codigoGerado = (100000 + Random().nextInt(900000)).toString();
    setState(() => codigoEnviado = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(backgroundColor: Colors.green, duration: Duration(seconds: 20), content: Text('Codigo SineGo: $codigoGerado')),
    );
  }

  Future<void> validarEEntrar() async {
    if (codigoCtrl.text.trim() != codigoGerado) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Codigo incorreto!')));
      return;
    }
    setState(() => carregando = true);
    try {
      String contato = contatoCtrl.text.trim();
      final senha = senhaCtrl.text.trim();
      final String emailAuth = contato.contains('@')
          ? contato
          : '${contato.replaceAll(RegExp(r'[^0-9]'), '')}@cliente.sinego.app';

      UserCredential cred;
      try {
        cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: emailAuth, password: senha);
      } catch (e) {
        cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: emailAuth, password: senha);
      }

      final uid = cred.user!.uid;
      final novaSessao = '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
      kSessaoAtualDispositivo = novaSessao;

      final docRef = FirebaseFirestore.instance.collection('usuarios').doc(uid);
      final snap = await docRef.get();
      final isAdmin = emailAuth.toLowerCase() == kAdminEmail.toLowerCase();

      if (!snap.exists) {
        await docRef.set({
          'uid': uid,
          'email': contato,
          'role': isAdmin ? 'admin' : 'cliente',
          'status': isAdmin ? 'vitalicio' : 'aguardando_pix',
          'nivel_plano': 'essencial',
          'plano_atual': isAdmin ? 'Administrador' : 'Aguardando Pagamento PIX',
          'valor_pago': 0.0,
          'session_id': novaSessao,
          'expira_em': Timestamp.fromDate(DateTime.now()),
        });
      } else {
        await docRef.update({'session_id': novaSessao});
      }

      if (!mounted) return;
      if (isAdmin || !widget.irDiretoParaPix) {
        Navigator.pop(context);
      } else {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => PlanosPixScreen()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ativar Assinatura SineGo')),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('Confirme seu E-mail ou Celular para gerar o QR Code PIX.', textAlign: TextAlign.center, style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
          SizedBox(height: 16),
          TextField(controller: contatoCtrl, decoration: InputDecoration(labelText: 'E-mail ou Celular com DDD')),
          TextField(controller: senhaCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Senha (6+ digitos)')),
          SizedBox(height: 16),
          if (!codigoEnviado)
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)), onPressed: gerarCodigo, child: Text('Enviar Codigo'))
          else ...[
            TextField(controller: codigoCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Codigo de 6 digitos')),
            SizedBox(height: 12),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: carregando ? null : validarEEntrar, child: Text('Confirmar e Ir para o PIX')),
          ],
        ]),
      ),
    );
  }
}

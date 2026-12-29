import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'tela_pix.dart';
import 'teclado_tv.dart';

export 'telas_extra.dart';
export 'tela_dashboard.dart';
export 'tela_pix.dart';

const String kAdminEmail = "charley_lucas@hotmail.com";
String kSessaoAtualDispositivo = "";

class LoginCodigoScreen extends StatefulWidget {
  final bool irDiretoParaPix;
  LoginCodigoScreen({this.irDiretoParaPix = false});

  @override
  State<LoginCodigoScreen> createState() => _LoginCodigoScreenState();
}

class _LoginCodigoScreenState extends State<LoginCodigoScreen> {
  final emailCtrl = TextEditingController();
  final senhaCtrl = TextEditingController();
  bool modoCadastro = false;
  bool aguardandoConfirmacaoEmail = false;
  bool carregando = false;
  int campoAtivoTV = 0;

  void digitarTV(String t) => setState(() => (campoAtivoTV == 0 ? emailCtrl : senhaCtrl).text += t);
  void apagarTV() {
    final c = campoAtivoTV == 0 ? emailCtrl : senhaCtrl;
    if (c.text.isNotEmpty) setState(() => c.text = c.text.substring(0, c.text.length - 1));
  }

  Future<void> entrarOuCadastrar() async {
    final email = emailCtrl.text.trim();
    final senha = senhaCtrl.text.trim();
    if (!email.contains('@') || senha.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Digite um e-mail valido e senha de pelo menos 6 caracteres.')));
      return;
    }
    setState(() => carregando = true);
    try {
      UserCredential cred;
      if (modoCadastro) {
        cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: senha);
        await cred.user!.sendEmailVerification();
        setState(() => aguardandoConfirmacaoEmail = true);
        return;
      } else {
        cred = await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: senha);
      }
      await finalizarAcessoUsuario(cred.user!);
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text('Erro: ${e.message}')));
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> verificarLinkEmail() async {
    setState(() => carregando = true);
    try {
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && (user.emailVerified || user.email?.toLowerCase() == kAdminEmail.toLowerCase())) {
        await finalizarAcessoUsuario(user);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.orange, content: Text('Clique no link enviado ao seu e-mail primeiro.')));
      }
    } finally {
      if (mounted) setState(() => carregando = false);
    }
  }

  Future<void> finalizarAcessoUsuario(User user) async {
    final uid = user.uid;
    final email = user.email ?? '';
    final isAdmin = email.toLowerCase() == kAdminEmail.toLowerCase();
    final novaSessao = '${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
    kSessaoAtualDispositivo = novaSessao;

    final docRef = FirebaseFirestore.instance.collection('usuarios').doc(uid);
    if (!(await docRef.get()).exists) {
      await docRef.set({
        'uid': uid,
        'email': email,
        'role': isAdmin ? 'admin' : 'cliente',
        'status': isAdmin ? 'vitalicio' : 'teste',
        'nivel_plano': isAdmin ? 'completo' : 'essencial',
        'plano_atual': isAdmin ? 'Administrador Vitalicio' : '5 Dias Gratis (1 Tela)',
        'valor_pago': 0.0,
        'session_id': novaSessao,
        'expira_em': Timestamp.fromDate(DateTime.now().add(Duration(days: 5))),
      });
    } else {
      await docRef.update({'session_id': novaSessao});
    }
    if (mounted && Navigator.canPop(context)) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isTV = MediaQuery.of(context).size.width > 700;
    return Scaffold(
      backgroundColor: Color(0xFF0A0C10),
      resizeToAvoidBottomInset: false,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: isTV
              ? Container(
                  constraints: BoxConstraints(maxWidth: 880),
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Color(0xFF141821), borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    Expanded(flex: 5, child: TecladoVirtualTV(onTecla: digitarTV, onApagar: apagarTV)),
                    SizedBox(width: 24),
                    Expanded(
                      flex: 4,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('Entrar na Smart TV', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 14),
                        InkWell(onTap: () => setState(() => campoAtivoTV = 0), child: Container(padding: EdgeInsets.all(12), decoration: BoxDecoration(color: Color(0xFF0E1117), borderRadius: BorderRadius.circular(8), border: Border.all(color: campoAtivoTV == 0 ? Color(0xFFE50914) : Colors.white24, width: 2)), child: Text(emailCtrl.text.isEmpty ? '1. Clique para E-mail' : emailCtrl.text))),
                        SizedBox(height: 10),
                        InkWell(onTap: () => setState(() => campoAtivoTV = 1), child: Container(padding: EdgeInsets.all(12), decoration: BoxDecoration(color: Color(0xFF0E1117), borderRadius: BorderRadius.circular(8), border: Border.all(color: campoAtivoTV == 1 ? Color(0xFFE50914) : Colors.white24, width: 2)), child: Text(senhaCtrl.text.isEmpty ? '2. Clique para Senha' : ('*' * senhaCtrl.text.length)))),
                        SizedBox(height: 14),
                        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(46)), onPressed: carregando ? null : entrarOuCadastrar, child: Text(carregando ? 'Conectando...' : (modoCadastro ? 'Cadastrar' : 'ENTRAR AGORA'))),
                        TextButton(onPressed: () => setState(() => modoCadastro = !modoCadastro), child: Text(modoCadastro ? 'Ja tenho conta' : 'Criar Conta (5 Dias Gratis)', style: TextStyle(color: Colors.amber))),
                      ]),
                    ),
                  ]),
                )
              : Container(
                  constraints: BoxConstraints(maxWidth: 420),
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(color: Color(0xFF141821), borderRadius: BorderRadius.circular(16)),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(aguardandoConfirmacaoEmail ? 'Confirme seu E-mail' : 'SineGo', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 16),
                    if (!aguardandoConfirmacaoEmail) ...[
                      TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'E-mail')),
                      TextField(controller: senhaCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Senha (6+ digitos)')),
                      SizedBox(height: 18),
                      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(48)), onPressed: carregando ? null : entrarOuCadastrar, child: Text(modoCadastro ? 'Cadastrar e Receber E-mail' : 'Entrar')),
                      TextButton(onPressed: () => setState(() => modoCadastro = !modoCadastro), child: Text(modoCadastro ? 'Ja tenho conta' : 'Criar Conta (5 Dias Gratis)', style: TextStyle(color: Colors.amber))),
                    ] else ...[
                      ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: carregando ? null : verificarLinkEmail, child: Text('Ja confirmei meu e-mail • Entrar')),
                    ],
                  ]),
                ),
        ),
      ),
    );
  }
}

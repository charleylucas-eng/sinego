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
      String msg = 'Verifique seu e-mail e senha.';
      if (e.code == 'email-already-in-use') msg = 'Este e-mail ja possui conta. Clique em Entrar.';
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') msg = 'Conta nao encontrada ou senha incorreta.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text(msg)));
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.orange, content: Text('Abra seu e-mail e clique no link de confirmacao primeiro.')));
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
    final snap = await docRef.get();

    if (!snap.exists) {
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

    if (!mounted) return;
    if (Navigator.canPop(context)) {
      if (!isAdmin && widget.irDiretoParaPix) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (c) => PlanosPixScreen()));
      } else {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0A0C10),
      resizeToAvoidBottomInset: false,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Container(
            constraints: BoxConstraints(maxWidth: 420),
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(color: Color(0xFF141821), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Image.asset('assets/logo.png', height: 64, errorBuilder: (c, e, s) => Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 60)),
              SizedBox(height: 12),
              Text(aguardandoConfirmacaoEmail ? 'Confirme seu E-mail' : (modoCadastro ? 'Criar Conta SineGo' : 'Entrar no SineGo'), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              SizedBox(height: 6),
              Text(
                aguardandoConfirmacaoEmail
                    ? 'Enviamos um link de ativacao para ${emailCtrl.text.trim()}. Clique no link enviado para liberar seus 5 dias gratis.'
                    : 'Filmes, series e TV ao vivo no celular e Smart TV.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              SizedBox(height: 20),
              if (!aguardandoConfirmacaoEmail) ...[
                TextField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(labelText: 'E-mail', prefixIcon: Icon(Icons.email_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
                SizedBox(height: 14),
                TextField(
                  controller: senhaCtrl,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => entrarOuCadastrar(),
                  decoration: InputDecoration(labelText: 'Senha (minimo 6 digitos)', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                ),
                SizedBox(height: 18),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                  onPressed: carregando ? null : entrarOuCadastrar,
                  child: carregando ? CircularProgressIndicator(color: Colors.white) : Text(modoCadastro ? 'Cadastrar e Receber E-mail' : 'Entrar', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
                SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => modoCadastro = !modoCadastro),
                  child: Text(modoCadastro ? 'Ja tem conta? Fazer Login' : 'Novo por aqui? Crie sua conta (5 Dias Gratis)', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                ),
              ] else ...[
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size.fromHeight(50)),
                  onPressed: carregando ? null : verificarLinkEmail,
                  icon: Icon(Icons.check_circle),
                  label: Text('Ja confirmei meu e-mail • Entrar', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                TextButton(
                  onPressed: () => FirebaseAuth.instance.currentUser?.sendEmailVerification(),
                  child: Text('Reenviar e-mail de confirmacao', style: TextStyle(color: Colors.white70)),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

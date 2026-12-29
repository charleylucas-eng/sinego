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
  int campoAtivoTV = 0; // 0 = E-mail, 1 = Senha

  final List<String> teclasTV = [
    '1','2','3','4','5','6','7','8','9','0',
    'q','w','e','r','t','y','u','i','o','p',
    'a','s','d','f','g','h','j','k','l','_',
    'z','x','c','v','b','n','m','@','.','-',
  ];

  void digitarTeclaTV(String tecla) {
    final ctrl = campoAtivoTV == 0 ? emailCtrl : senhaCtrl;
    setState(() {
      ctrl.text = ctrl.text + tecla;
    });
  }

  void apagarTeclaTV() {
    final ctrl = campoAtivoTV == 0 ? emailCtrl : senhaCtrl;
    if (ctrl.text.isNotEmpty) {
      setState(() {
        ctrl.text = ctrl.text.substring(0, ctrl.text.length - 1);
      });
    }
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
    final isTV = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      backgroundColor: Color(0xFF0A0C10),
      resizeToAvoidBottomInset: false,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: isTV ? layoutSmartTV() : layoutCelular(),
        ),
      ),
    );
  }

  Widget layoutSmartTV() {
    return Container(
      constraints: BoxConstraints(maxWidth: 880),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(color: Color(0xFF141821), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.white12)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Lado Esquerdo: Teclado Virtual Controle Remoto (Nunca Trava)
        Expanded(
          flex: 5,
          child: Column(children: [
            Text('Use as setas e OK do controle remoto', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 10, crossAxisSpacing: 4, mainAxisSpacing: 4, childAspectRatio: 1.1),
              itemCount: teclasTV.length,
              itemBuilder: (c, i) => ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E2433), padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6))),
                onPressed: () => digitarTeclaTV(teclasTV[i]),
                child: Text(teclasTV[i], style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
            SizedBox(height: 8),
            Row(children: [
              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E2433)), onPressed: () => digitarTeclaTV('@gmail.com'), child: Text('@gmail.com', style: TextStyle(fontSize: 11)))),
              SizedBox(width: 4),
              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E2433)), onPressed: () => digitarTeclaTV('@hotmail.com'), child: Text('@hotmail.com', style: TextStyle(fontSize: 11)))),
              SizedBox(width: 4),
              ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade900), onPressed: apagarTeclaTV, icon: Icon(Icons.backspace, size: 16), label: Text('Apagar', style: TextStyle(fontSize: 11))),
            ]),
          ]),
        ),
        SizedBox(width: 24),
        // Lado Direito: Campos E-mail, Senha e Entrar
        Expanded(
          flex: 4,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Image.asset('assets/logo.png', height: 48, errorBuilder: (c, e, s) => Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 48)),
            SizedBox(height: 8),
            Text(modoCadastro ? 'Criar Conta SineGo' : 'Entrar na Smart TV', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 14),
            InkWell(
              onTap: () => setState(() => campoAtivoTV = 0),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(color: Color(0xFF0E1117), borderRadius: BorderRadius.circular(8), border: Border.all(color: campoAtivoTV == 0 ? Color(0xFFE50914) : Colors.white24, width: 2)),
                child: Text(emailCtrl.text.isEmpty ? '1. Clique aqui para digitar E-mail' : emailCtrl.text, style: TextStyle(color: emailCtrl.text.isEmpty ? Colors.white54 : Colors.white, fontSize: 14)),
              ),
            ),
            SizedBox(height: 10),
            InkWell(
              onTap: () => setState(() => campoAtivoTV = 1),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(color: Color(0xFF0E1117), borderRadius: BorderRadius.circular(8), border: Border.all(color: campoAtivoTV == 1 ? Color(0xFFE50914) : Colors.white24, width: 2)),
                child: Text(senhaCtrl.text.isEmpty ? '2. Clique aqui para digitar Senha' : ('*' * senhaCtrl.text.length), style: TextStyle(color: senhaCtrl.text.isEmpty ? Colors.white54 : Colors.white, fontSize: 14)),
              ),
            ),
            SizedBox(height: 14),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(46)),
              onPressed: carregando ? null : entrarOuCadastrar,
              child: Text(carregando ? 'Conectando...' : (modoCadastro ? 'Cadastrar e Confirmar E-mail' : 'ENTRAR AGORA'), style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            TextButton(
              onPressed: () => setState(() => modoCadastro = !modoCadastro),
              child: Text(modoCadastro ? 'Ja tenho conta • Entrar' : 'Criar Conta (5 Dias Gratis)', style: TextStyle(color: Colors.amber, fontSize: 12)),
            ),
          ]),

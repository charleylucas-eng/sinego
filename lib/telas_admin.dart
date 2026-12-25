import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;

export 'telas_extra.dart';
export 'tela_dashboard.dart';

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
      body: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: 400),
          padding: EdgeInsets.all(20),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('7 Dias Gratis • 1 Aparelho por vez', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'E-mail', border: OutlineInputBorder())),
            SizedBox(height: 12),
            TextField(controller: senhaCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Senha (6+ digitos)', border: OutlineInputBorder())),
            SizedBox(height: 16),
            if (!codigoEnviado)
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(48)), onPressed: gerarCodigo, child: Text('Enviar Codigo de Verificacao'))
            else ...[
              TextField(controller: codigoCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Digite o Codigo de 6 digitos', border: OutlineInputBorder())),
              SizedBox(height: 12),
              ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: Size.fromHeight(48)), onPressed: carregando ? null : validarEEntrar, child: carregando ? CircularProgressIndicator(color: Colors.white) : Text('Confirmar e Entrar')),
            ],
          ]),
        ),
      ),
    );
  }
}

class PlanosPixScreen extends StatefulWidget {
  final bool forcarCompleto;
  PlanosPixScreen({this.forcarCompleto = false});
  @override
  State<PlanosPixScreen> createState() => _PlanosPixScreenState();
}

class _PlanosPixScreenState extends State<PlanosPixScreen> {
  String cat = 'essencial';
  String ciclo = 'Mensal';
  String? qrPix;
  String? idPag;
  bool gerando = false;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    cat = widget.forcarCompleto ? 'completo' : 'essencial';
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> gerarPix(String token, double valor) async {
    setState(() => gerando = true);
    try {
      final user = FirebaseAuth.instance.currentUser!;
      final uri = Uri.https('api.mercadopago' + '.com', '/v1/payments');
      final res = await http.post(
        uri,
        headers: {'Authorization': 'Bearer $token', 'Content-Type': 'application/json', 'X-Idempotency-Key': '${user.uid}_${DateTime.now().millisecondsSinceEpoch}'},
        body: jsonEncode({'transaction_amount': valor, 'description': 'SineGo $cat $ciclo', 'payment_method_id': 'pix', 'payer': {'email': user.email}}),
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 201) {
        setState(() {
          idPag = data['id'].toString();
          qrPix = data['point_of_interaction']['transaction_data']['qr_code'];
        });
        timer = Timer.periodic(Duration(seconds: 4), (t) async {
          final r = await http.get(Uri.https('api.mercadopago' + '.com', '/v1/payments/$idPag'), headers: {'Authorization': 'Bearer $token'});
          if (r.statusCode == 200 && jsonDecode(r.body)['status'] == 'approved') {
            timer?.cancel();
            final dias = ciclo == 'Trimestral' ? 90 : (ciclo == 'Anual' ? 365 : 30);
            await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).update({
              'status': 'ativo',
              'nivel_plano': cat,
              'plano_atual': '${cat == 'completo' ? 'VIP Multi-Telas' : 'Essencial 1 Tela'} ($ciclo)',
              'valor_pago': valor,
              'expira_em': Timestamp.fromDate(DateTime.now().add(Duration(days: dias))),
            });
            if (mounted) Navigator.pop(context);
          }
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Configure o Access Token Mercado Pago na Engrenagem ADM.')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro PIX: $e')));
    } finally {
      if (mounted) setState(() => gerando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('config_adm').doc('geral').snapshots(),
      builder: (context, snap) {
        if (!snap.hasData) return Scaffold(body: Center(child: CircularProgressIndicator()));
        final cfg = snap.data!.data() as Map<String, dynamic>;
        final pM = (cfg['${cat}_mensal'] ?? 12.99).toDouble();
        final pT = (cfg['${cat}_trimestral'] ?? 34.90).toDouble();
        final pA = (cfg['${cat}_anual'] ?? 119.90).toDouble();
        final val = ciclo == 'Trimestral' ? pT : (ciclo == 'Anual' ? pA : pM);

        return Scaffold(
          appBar: AppBar(title: Text('Assinar SineGo via PIX')),
          body: ListView(padding: EdgeInsets.all(16), children: [
            Row(children: [
              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: cat == 'essencial' ? Color(0xFFE50914) : Colors.white12), onPressed: () => setState(() { cat = 'essencial'; qrPix = null; }), child: Text('Essencial (1 Tela)'))),
              SizedBox(width: 8),
              Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: cat == 'completo' ? Color(0xFFE50914) : Colors.white12), onPressed: () => setState(() { cat = 'completo'; qrPix = null; }), child: Text('VIP (Multi-Telas)'))),
            ]),
            SizedBox(height: 10),
            ListTile(title: Text('Mensal (30 dias) - R\$ ${pM.toStringAsFixed(2)}'), trailing: Icon(ciclo == 'Mensal' ? Icons.check_circle : Icons.circle_outlined, color: Color(0xFFE50914)), onTap: () => setState(() { ciclo = 'Mensal'; qrPix = null; })),
            ListTile(title: Text('Trimestral (90 dias) - R\$ ${pT.toStringAsFixed(2)}'), trailing: Icon(ciclo == 'Trimestral' ? Icons.check_circle : Icons.circle_outlined, color: Color(0xFFE50914)), onTap: () => setState(() { ciclo = 'Trimestral'; qrPix = null; })),
            ListTile(title: Text('Anual (365 dias) - R\$ ${pA.toStringAsFixed(2)}'), trailing: Icon(ciclo == 'Anual' ? Icons.check_circle : Icons.circle_outlined, color: Color(0xFFE50914)), onTap: () => setState(() { ciclo = 'Anual'; qrPix = null; })),
            SizedBox(height: 12),

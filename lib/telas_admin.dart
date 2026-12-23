import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;

const String kAdminEmail = "charley_lucas@hotmail.com";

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
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, duration: Duration(seconds: 12), content: Text('Codigo SineGo: $codigoGerado')));
  }

  Future validarEEntrar() async {
    if (codigoCtrl.text.trim() != codigoGerado) return;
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
      final docRef = FirebaseFirestore.instance.collection('usuarios').doc(uid);
      if (!(await docRef.get()).exists) {
        final isAdmin = email.toLowerCase() == kAdminEmail.toLowerCase();
        await docRef.set({
          'uid': uid,
          'email': email,
          'role': isAdmin ? 'admin' : 'cliente',
          'status': isAdmin ? 'vitalicio' : 'teste',
          'nivel_plano': 'essencial',
          'plano_atual': isAdmin ? 'Administrador' : '7 Dias Gratis',
          'valor_pago': 0.0,
          'expira_em': Timestamp.fromDate(DateTime.now().add(Duration(days: 7))),
        });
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
            TextField(controller: emailCtrl, decoration: InputDecoration(labelText: 'E-mail', border: OutlineInputBorder())),
            SizedBox(height: 12),
            TextField(controller: senhaCtrl, obscureText: true, decoration: InputDecoration(labelText: 'Senha (6+ digitos)', border: OutlineInputBorder())),
            SizedBox(height: 16),
            if (!codigoEnviado)
              ElevatedButton(onPressed: gerarCodigo, child: Text('Enviar Codigo'))
            else ...[
              TextField(controller: codigoCtrl, decoration: InputDecoration(labelText: 'Codigo de 6 digitos', border: OutlineInputBorder())),
              SizedBox(height: 12),
              ElevatedButton(onPressed: carregando ? null : validarEEntrar, child: Text('Confirmar e Entrar')),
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

  Future gerarPix(String token, double valor) async {
    final user = FirebaseAuth.instance.currentUser!;
    final res = await http.post(
      Uri.parse('https://mercadopago.com'),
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
        final r = await http.get(Uri.parse('https://mercadopago.com'), headers: {'Authorization': 'Bearer $token'});
        if (r.statusCode == 200 && jsonDecode(r.body)['status'] == 'approved') {
          timer?.cancel();
          final dias = ciclo == 'Trimestral' ? 90 : (ciclo == 'Anual' ? 365 : 30);
          await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).update({
            'status': 'ativo',
            'nivel_plano': cat,
            'plano_atual': '$cat ($ciclo)',
            'valor_pago': valor,
            'expira_em': Timestamp.fromDate(DateTime.now().add(Duration(days: dias))),
          });
          if (mounted) Navigator.pop(context);
        }
      });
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
          appBar: AppBar(title: Text('Assinar SineGo')),
          body: ListView(padding: EdgeInsets.all(16), children: [
            Row(children: [
              Expanded(child: ElevatedButton(onPressed: () => setState(() => cat = 'essencial'), child: Text('Essencial (R\$ 12,99+)'))),
              SizedBox(width: 8),
              Expanded(child: ElevatedButton(onPressed: () => setState(() => cat = 'completo'), child: Text('Completo VIP (R\$ 39,90+)'))),
            ]),
            ListTile(title: Text('Mensal - R\$ ${pM.toStringAsFixed(2)}'), onTap: () => setState(() => ciclo = 'Mensal')),
            ListTile(title: Text('Trimestral - R\$ ${pT.toStringAsFixed(2)}'), onTap: () => setState(() => ciclo = 'Trimestral')),
            ListTile(title: Text('Anual - R\$ ${pA.toStringAsFixed(2)}'), onTap: () => setState(() => ciclo = 'Anual')),
            ElevatedButton(onPressed: () => gerarPix(cfg['mp_access_token'] ?? '', val), child: Text('Gerar PIX R\$ ${val.toStringAsFixed(2)}')),
            if (qrPix != null) ...[
              SizedBox(height: 12),
              Center(child: Container(color: Colors.white, padding: EdgeInsets.all(8), child: QrImageView(data: qrPix!, size: 180))),
              ElevatedButton(onPressed: () => Clipboard.setData(ClipboardData(text: qrPix!)), child: Text('Copiar PIX')),
            ],
          ]),
        );
      },
    );
  }
}

class AdminDashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('config_adm').doc('geral').snapshots(),
      builder: (context, cfgSnap) {
        if (!cfgSnap.hasData) return Scaffold(body: Center(child: CircularProgressIndicator()));
        final cfg = cfgSnap.data!.data() as Map<String, dynamic>;
        final cEss = (cfg['custo_fornecedor_essencial'] ?? 0.0).toDouble();
        final cComp = (cfg['custo_fornecedor_completo'] ?? 0.0).toDouble();

        return Scaffold(
          appBar: AppBar(
            title: Text('Painel ADM & Lucros'),
            actions: [
              IconButton(icon: Icon(Icons.playlist_add), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ImportarCatalogoScreen()))),
              IconButton(icon: Icon(Icons.settings, color: Colors.amber), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => EngrenagemConfigScreen()))),
            ],
          ),
          body: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
            builder: (context, snap) {
              if (!snap.hasData) return Center(child: CircularProgressIndicator());
              final docs = snap.data!.docs;
              int teste = 0, ess = 0, comp = 0;
              double bruto = 0;
              for (var d in docs) {
                final m = d.data() as Map<String, dynamic>;
                if (m['status'] == 'teste') teste++;
                if (m['status'] == 'ativo') {
                  bruto += (m['valor_pago'] ?? 0.0).toDouble();
                  if (m['nivel_plano'] == 'essencial') ess++; else comp++;
                }
              }

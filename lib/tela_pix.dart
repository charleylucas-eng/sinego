import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;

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
            ListTile(title: Text('Mensal (30 dias) - R\$ ${pM.toStringAsFixed(2)}'), onTap: () => setState(() { ciclo = 'Mensal'; qrPix = null; })),
            ListTile(title: Text('Trimestral (90 dias) - R\$ ${pT.toStringAsFixed(2)}'), onTap: () => setState(() { ciclo = 'Trimestral'; qrPix = null; })),
            ListTile(title: Text('Anual (365 dias) - R\$ ${pA.toStringAsFixed(2)}'), onTap: () => setState(() { ciclo = 'Anual'; qrPix = null; })),
            ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF00E676)), onPressed: gerando ? null : () => gerarPix(cfg['mp_access_token'] ?? '', val), child: Text('Gerar PIX R\$ ${val.toStringAsFixed(2)}', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
            if (qrPix != null) ...[
              SizedBox(height: 14),
              Center(child: Container(color: Colors.white, padding: EdgeInsets.all(10), child: QrImageView(data: qrPix!, size: 185))),
              ElevatedButton(onPressed: () => Clipboard.setData(ClipboardData(text: qrPix!)), child: Text('Copiar Codigo PIX')),
            ],
          ]),
        );
      },
    );
  }
}

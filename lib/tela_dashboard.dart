import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'telas_extra.dart';

class AdminDashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Painel ADM & Lucros'),
        actions: [
          IconButton(icon: Icon(Icons.add_circle, color: Colors.green, size: 28), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ImportarCatalogoScreen()))),
          IconButton(icon: Icon(Icons.settings, color: Colors.amber, size: 26), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => EngrenagemConfigScreen()))),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('usuarios').snapshots(),
        builder: (context, uSnap) {
          final List<QueryDocumentSnapshot> users = uSnap.hasData ? uSnap.data!.docs : [];
          int testes = 0, pagantes = 0;
          double bruto = 0.0;
          for (var d in users) {
            final m = d.data() as Map<String, dynamic>;
            if (m['status'] == 'teste') testes++;
            if (m['status'] == 'ativo') {
              pagantes++;
              bruto += (m['valor_pago'] ?? 0.0).toDouble();
            }
          }
          return ListView(padding: EdgeInsets.all(14), children: [
            Card(
              color: Color(0xFF151922),
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('RESUMO FINANCEIRO', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                  SizedBox(height: 10),
                  Text('Usuarios em Teste (5 Dias): $testes'),
                  Text('Assinantes Pagantes Ativos: $pagantes'),
                  Divider(height: 20),
                  Text('Faturamento Bruto: R\$ ${bruto.toStringAsFixed(2)}', style: TextStyle(color: Colors.greenAccent, fontSize: 18, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black, minimumSize: Size.fromHeight(44)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => EngrenagemConfigScreen())),
              icon: Icon(Icons.settings),
              label: Text('Configurar Chave PIX, Token e Precos', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            SizedBox(height: 14),
            Text('Clientes Cadastrados:', style: TextStyle(fontWeight: FontWeight.bold)),
            ...users.map((d) {
              final m = d.data() as Map<String, dynamic>;
              return ListTile(
                title: Text(m['email'] ?? ''),
                subtitle: Text('${m['plano_atual'] ?? ''} • Status: ${m['status'] ?? ''}'),
                trailing: IconButton(
                  icon: Icon(Icons.verified, color: Colors.green),
                  onPressed: () => FirebaseFirestore.instance.collection('usuarios').doc(d.id).update({'status': 'vitalicio', 'plano_atual': 'Liberado Manual ADM'}),
                ),
              );
            }).toList(),
          ]);
        },
      ),
    );
  }
}

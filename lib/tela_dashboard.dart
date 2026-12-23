import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'telas_extra.dart';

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
            title: Text('Painel ADM e Lucros'),
            actions: [
              IconButton(
                icon: Icon(Icons.playlist_add),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => ImportarCatalogoScreen())),
              ),
              IconButton(
                icon: Icon(Icons.settings, color: Colors.amber),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => EngrenagemConfigScreen())),
              ),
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
              final repasse = (ess * cEss) + (comp * cComp);
              return Column(children: [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Teste: $teste | Recebido: R\$ ${bruto.toStringAsFixed(2)} | Fornecedor: R\$ ${repasse.toStringAsFixed(2)} | Lucro: R\$ ${(bruto - repasse).toStringAsFixed(2)}'),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (c, i) {
                      final m = docs[i].data() as Map<String, dynamic>;
                      final vit = m['status'] == 'vitalicio';
                      return ListTile(
                        title: Text(m['email'] ?? ''),
                        subtitle: Text('${m['status']} - ${m['plano_atual'] ?? ''}'),
                        trailing: ElevatedButton(
                          onPressed: () => docs[i].reference.update({'status': vit ? 'ativo' : 'vitalicio'}),
                          child: Text(vit ? 'Vitalicio ON' : 'Dar Vitalicio'),
                        ),
                      );
                    },
                  ),
                ),
              ]);
            },
          ),
        );
      },
    );
  }
}

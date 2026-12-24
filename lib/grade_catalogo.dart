import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dados_instantaneos.dart';

class GradeCatalogoWidget extends StatefulWidget {
  final String filtroCat;
  final String filtroIdioma;
  final String textoBusca;
  final bool isWatch;
  final bool isTV;
  final Function(Map<String, dynamic>) onClicarItem;

  GradeCatalogoWidget({required this.filtroCat, required this.filtroIdioma, required this.textoBusca, required this.isWatch, required this.isTV, required this.onClicarItem});

  @override
  State<GradeCatalogoWidget> createState() => _GradeCatalogoWidgetState();
}

class _GradeCatalogoWidgetState extends State<GradeCatalogoWidget> {
  final List<Map<String, dynamic>> itensLocais = [];

  @override
  void initState() {
    super.initState();
    itensLocais.addAll(obterItensInstantaneos());
    buscarExtrasOnline();
  }

  Future<void> buscarExtrasOnline() async {
    final tags = [
      {'tag': 'gospel', 'rotulo': 'Gospel / Evangelico 24h'},
      {'tag': 'sertanejo', 'rotulo': 'Sertanejo / Modao 24h'},
      {'tag': 'hiphop', 'rotulo': 'Hip-Hop / Rap 24h'},
      {'tag': 'goiania', 'rotulo': 'Goiania Goias Ao Vivo'},
    ];
    for (var r in tags) {
      try {
        final uri = Uri.https('de1.api.radio-browser' + '.info', '/json/stations/byname/${r['tag']}', {'limit': '8', 'hidebroken': 'true'});
        final res = await http.get(uri);
        if (res.statusCode == 200) {
          final List lista = jsonDecode(res.body);
          for (var st in lista) {
            final url = (st['url_resolved'] ?? '').toString();
            if (url.startsWith('http')) {
              itensLocais.add({'titulo': (st['name'] ?? 'Radio 24h').toString().trim(), 'categoria': 'Musicas 24h', 'local': r['rotulo'], 'idioma': 'Dublado', 'capa_url': (st['favicon'] ?? '').toString(), 'stream_url': url});
            }
          }
          if (mounted) setState(() {});
        }
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('catalogo_v5').snapshots(),
      builder: (context, s) {
        final List<Map<String, dynamic>> todos = [...itensLocais];
        if (s.hasData) {
          for (var doc in s.data!.docs) {
            todos.add(doc.data() as Map<String, dynamic>);
          }
        }
        final filtrados = todos.where((m) {
          final titulo = (m['titulo'] ?? '').toString().toLowerCase();
          final local = (m['local'] ?? '').toString().toLowerCase();
          final cat = (m['categoria'] ?? '').toString();
          final idioma = (m['idioma'] ?? 'Dublado').toString();
          return (widget.filtroCat == 'Todos' || cat == widget.filtroCat) &&
              (widget.filtroIdioma == 'Todos' || idioma == widget.filtroIdioma) &&
              (widget.textoBusca.isEmpty || titulo.contains(widget.textoBusca) || local.contains(widget.textoBusca));
        }).toList();

        return GridView.builder(
          padding: EdgeInsets.all(10),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: widget.isWatch ? 2 : (widget.isTV ? 5 : 3), childAspectRatio: 0.68, crossAxisSpacing: 8, mainAxisSpacing: 8),
          itemCount: filtrados.length,
          itemBuilder: (c, i) {
            final item = filtrados[i];
            final isMusica = item['categoria'] == 'Musicas 24h';
            return InkWell(
              onTap: () => widget.onClicarItem(item),
              child: Container(
                decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                      child: (item['capa_url'] ?? '').toString().isNotEmpty
                          ? Image.network(item['capa_url'], fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(isMusica ? Icons.music_note : Icons.play_circle_outline, size: 40, color: Color(0xFFE50914)))
                          : Container(color: Color(0xFF1E2433), child: Icon(isMusica ? Icons.headphones : Icons.live_tv, size: 44, color: Color(0xFFE50914))),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item['titulo'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text('${item['local'] ?? item['categoria']}', maxLines: 1, style: TextStyle(fontSize: 10, color: Colors.white60)),
                    ]),
                  ),
                ]),
              ),
            );
          },
        );
      },
    );
  }
}

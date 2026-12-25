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
    buscarTodosCanaisEstadosEMundo();
  }

  Future<void> buscarTodosCanaisEstadosEMundo() async {
    // 1. Puxa TODOS os canais abertos e regionais do Brasil (Bahia, SP, Amazonas, Goias, etc.)
    try {
      final uriBR = Uri.https('iptv-org.github' + '.io', '/iptv/countries/br.m3u');
      final res = await http.get(uriBR);
      if (res.statusCode == 200) {
        final linhas = res.body.split('\n');
        for (int i = 0; i < linhas.length - 1; i++) {
          if (linhas[i].startsWith('#EXTINF')) {
            final info = linhas[i];
            final link = linhas[i + 1].trim();
            if (link.startsWith('http')) {
              final nome = info.contains(',') ? info.split(',').last.trim() : 'TV Aberta Brasil';
              String logo = '';
              String grupo = 'Brasil Nacional / Estados';
              if (info.contains('tvg-logo="')) {
                final p = info.split('tvg-logo="');
                if (p.length > 1) logo = p[1].split('"')[0];
              }
              if (info.contains('group-title="')) {
                final g = info.split('group-title="');
                if (g.length > 1 && g[1].split('"')[0].isNotEmpty) {
                  grupo = '${g[1].split('"')[0]} • Brasil';
                }
              }
              itensLocais.add({
                'titulo': nome,
                'categoria': 'TV Aberta',
                'local': '$grupo Bahia Sao Paulo Amazonas Goias Rio Minas Nordeste Sul',
                'idioma': 'Dublado',
                'capa_url': logo,
                'stream_url': link,
              });
            }
          }
        }
        if (mounted) setState(() {});
      }
    } catch (_) {}

    // 2. Puxa Radios 24h de todos os ritmos
    final tags = [
      {'tag': 'gospel', 'rotulo': 'Gospel / Evangelico 24h'},
      {'tag': 'sertanejo', 'rotulo': 'Sertanejo / Modao 24h'},
      {'tag': 'hiphop', 'rotulo': 'Hip-Hop / Rap 24h'},
      {'tag': 'pagode', 'rotulo': 'Pagode / Samba 24h'},
    ];
    for (var r in tags) {
      try {
        final uri = Uri.https('de1.api.radio-browser' + '.info', '/json/stations/byname/${r['tag']}', {'limit': '10', 'hidebroken': 'true'});
        final res = await http.get(uri);
        if (res.statusCode == 200) {
          final List lista = jsonDecode(res.body);
          for (var st in lista) {
            final url = (st['url_resolved'] ?? '').toString();
            if (url.startsWith('http')) {
              itensLocais.add({
                'titulo': (st['name'] ?? 'Radio 24h').toString().trim(),
                'categoria': 'Musicas 24h',
                'local': r['rotulo'],
                'idioma': 'Dublado',
                'capa_url': (st['favicon'] ?? '').toString(),
                'stream_url': url,
              });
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
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: widget.isWatch ? 2 : (widget.isTV ? 5 : 3),
            childAspectRatio: 0.68,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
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
                          ? Image.network(item['capa_url'], fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(isMusica ? Icons.music_note : Icons.live_tv, size: 40, color: Color(0xFFE50914)))
                          : Container(color: Color(0xFF1E2433), child: Icon(isMusica ? Icons.headphones : Icons.live_tv, size: 44, color: Color(0xFFE50914))),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(item['titulo'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(item['categoria'] ?? '', maxLines: 1, style: TextStyle(fontSize: 10, color: Colors.white60)),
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

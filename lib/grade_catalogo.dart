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
    buscarExtras();
  }

  Future<void> buscarExtras() async {
    try {
      final uriBR = Uri.https('iptv-org.github' + '.io', '/iptv/countries/br.m3u');
      final res = await http.get(uriBR);
      if (res.statusCode == 200) {
        final linhas = res.body.split('\n');
        int c = 0;
        for (int i = 0; i < linhas.length - 1; i++) {
          if (linhas[i].startsWith('#EXTINF')) {
            final info = linhas[i];
            final link = linhas[i + 1].trim();
            if (link.startsWith('http')) {
              final nome = info.contains(',') ? info.split(',').last.trim() : 'TV Aberta';
              String logo = '';
              if (info.contains('tvg-logo="')) {
                final p = info.split('tvg-logo="');
                if (p.length > 1) logo = p[1].split('"')[0];
              }
              itensLocais.add({'titulo': nome, 'categoria': 'TV Aberta', 'local': 'Brasil Estados Locais', 'idioma': 'Dublado', 'capa_url': logo, 'stream_url': link});
              c++;
              if (c >= 40) break;
            }
          }
        }
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  Widget cardCapa(Map<String, dynamic> item, {double largura = 120}) {
    final isMusica = item['categoria'] == 'Musicas 24h';
    return InkWell(
      onTap: () => widget.onClicarItem(item),
      child: Container(
        width: largura,
        margin: EdgeInsets.only(right: 10),
        decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              child: (item['capa_url'] ?? '').toString().isNotEmpty
                  ? Image.network(item['capa_url'], fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(isMusica ? Icons.music_note : Icons.movie, size: 36, color: Color(0xFFE50914)))
                  : Container(color: Color(0xFF1E2433), child: Icon(isMusica ? Icons.headphones : Icons.live_tv, size: 38, color: Color(0xFFE50914))),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(6),
            child: Text(item['titulo'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          ),
        ]),
      ),
    );
  }

  Widget secaoHorizontal(String titulo, List<Map<String, dynamic>> lista) {
    if (lista.isEmpty) return SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Row(children: [
          Container(width: 4, height: 16, color: Color(0xFFE50914)),
          SizedBox(width: 8),
          Text(titulo, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
        ]),
      ),
      SizedBox(
        height: widget.isTV ? 210 : 175,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 12),
          itemCount: lista.length,
          itemBuilder: (c, i) => cardCapa(lista[i], largura: widget.isTV ? 145 : 118),
        ),
      ),
    ]);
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

        // Modo Tela Inicial Estilo YouCine (Fileiras Organizadas por Categoria)
        if (widget.filtroCat == 'Todos' && widget.textoBusca.isEmpty && widget.filtroIdioma == 'Todos') {
          final filmes = todos.where((m) => m['categoria'] == 'Filmes' || m['categoria'] == 'Lancamentos').toList();
          final series = todos.where((m) => m['categoria'] == 'Series').toList();
          final tvs = todos.where((m) => m['categoria'] == 'TV Aberta' || m['categoria'] == 'TV Fechada').toList();
          final musicas = todos.where((m) => m['categoria'] == 'Musicas 24h').toList();

          return ListView(padding: EdgeInsets.only(bottom: 20), children: [
            secaoHorizontal('Filmes Mais Assistidos', filmes),
            secaoHorizontal('Series em Alta', series),
            secaoHorizontal('TV Aberta & Canais Locais', tvs),
            secaoHorizontal('Radios & Musicas 24h', musicas),
          ]);
        }

        // Modo Aba Específica ou Pesquisa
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
          itemBuilder: (c, i) => cardCapa(filtrados[i]),
        );
      },
    );
  }
}

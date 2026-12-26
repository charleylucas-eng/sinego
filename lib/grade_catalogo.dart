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
  String subGenero = 'Todos';

  final generosFilmes = ['Todos', 'Acao & Crimes', 'Ficcao & Fantasia', 'Comedia & Familia', 'Terror & Suspense'];
  final generosSeries = ['Todos', 'Series Coreanas', 'Series em Alta'];

  @override
  void initState() {
    super.initState();
    itensLocais.addAll(obterItensInstantaneos());
    carregarAcervoFilmesReais();
    carregarCanaisAbertos();
  }

  Future<void> carregarAcervoFilmesReais() async {
    // Puxa filmes completos em MP4 direto do acervo publico Internet Archive (sem YouTube!)
    final colecoes = [
      {'q': 'collection:feature_films AND mediatype:movies', 'gen': 'Acao & Crimes', 'cat': 'Filmes'},
      {'q': 'collection:sci-fi_horror AND mediatype:movies', 'gen': 'Ficcao & Fantasia', 'cat': 'Filmes'},
      {'q': 'collection:classic_tv AND mediatype:movies', 'gen': 'Series em Alta', 'cat': 'Series'},
    ];
    for (var col in colecoes) {
      try {
        final uri = Uri.https('archive' + '.org', '/advancedsearch.php', {
          'q': col['q']!,
          'fl[]': 'identifier,title,description',
          'rows': '40',
          'page': '1',
          'output': 'json',
        });
        final res = await http.get(uri);
        if (res.statusCode == 200) {
          final docs = jsonDecode(res.body)['response']['docs'] as List;
          for (var d in docs) {
            final id = (d['identifier'] ?? '').toString();
            final tit = (d['title'] ?? '').toString();
            if (id.isNotEmpty && tit.isNotEmpty) {
              itensLocais.add({
                'titulo': tit,
                'categoria': col['cat'],
                'genero': col['gen'],
                'local': '${col['gen']} • HD',
                'idioma': 'Legendado',
                'sinopse': (d['description'] ?? 'Filme completo disponivel no catalogo SineGo.').toString(),
                'capa_url': 'https://archive' + '.org/services/img/$id',
                'stream_url': 'https://archive' + '.org/download/$id/${id}_512kb.mp4',
              });
            }
          }
          if (mounted) setState(() {});
        }
      } catch (_) {}
    }
  }

  Future<void> carregarCanaisAbertos() async {
    try {
      final res = await http.get(Uri.https('iptv-org.github' + '.io', '/iptv/countries/br.m3u'));
      if (res.statusCode == 200) {
        final linhas = res.body.split('\n');
        int c = 0;
        for (int i = 0; i < linhas.length - 1; i++) {
          if (linhas[i].startsWith('#EXTINF')) {
            final info = linhas[i];
            final link = linhas[i + 1].trim();
            if (link.startsWith('http')) {
              final nome = info.contains(',') ? info.split(',').last.trim() : 'TV Aberta';
              final logo = info.contains('tvg-logo="') ? info.split('tvg-logo="')[1].split('"')[0] : '';
              itensLocais.add({'titulo': nome, 'categoria': 'TV Aberta', 'genero': 'TV Aberta', 'local': 'Brasil Estados Locais', 'idioma': 'Dublado', 'sinopse': 'Transmissao ao vivo.', 'capa_url': logo, 'stream_url': link});
              if (++c >= 60) break;
            }
          }
        }
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  void abrirDetalhesCinema(Map<String, dynamic> item) {
    // Se for TV ao vivo ou Radio, toca direto; se for Filme ou Serie, abre ficha tecnica estilo cinema
    if (item['categoria'] == 'TV Aberta' || item['categoria'] == 'Musicas 24h') {
      widget.onClicarItem(item);
      return;
    }
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF12161F),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (c) => Padding(
        padding: EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(item['capa_url'] ?? '', width: 95, height: 135, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/logo.png', width: 95, height: 135, fit: BoxFit.cover)),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(item['titulo'] ?? '', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('${item['genero'] ?? item['categoria']} • ${item['idioma'] ?? 'HD'}', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(item['sinopse'] ?? 'Disponivel em alta definicao no SineGo.', maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white70, fontSize: 12)),
              ]),
            ),
          ]),
          SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(46)),
            onPressed: () {
              Navigator.pop(c);
              widget.onClicarItem(item);
            },
            icon: Icon(Icons.play_arrow, size: 24),
            label: Text('ASSISTIR AGORA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          ),
        ]),
      ),
    );
  }

  Widget bannerHero(Map<String, dynamic> destaque) {
    return InkWell(
      onTap: () => abrirDetalhesCinema(destaque),
      child: Container(
        height: widget.isTV ? 220 : 180,
        margin: EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), image: DecorationImage(image: AssetImage('assets/logo.png'), fit: BoxFit.cover)),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.92)])),
          padding: EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Color(0xFFE50914), borderRadius: BorderRadius.circular(4)), child: Text('DESTAQUE SINEGO • HD', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
                SizedBox(height: 4),
                Text(destaque['titulo'] ?? 'SineGo', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              ]),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              onPressed: () => abrirDetalhesCinema(destaque),
              icon: Icon(Icons.play_arrow),
              label: Text('Assistir', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget cardCapa(Map<String, dynamic> item, {double larg = 120}) {
    final capa = (item['capa_url'] ?? '').toString();
    return InkWell(
      onTap: () => abrirDetalhesCinema(item),
      child: Container(
        width: larg,
        margin: EdgeInsets.only(right: 10),
        decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              child: capa.isNotEmpty
                  ? Image.network(capa, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/logo.png', fit: BoxFit.cover))
                  : Image.asset('assets/logo.png', fit: BoxFit.cover),
            ),
          ),
          Padding(padding: EdgeInsets.all(6), child: Text(item['titulo'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
        ]),
      ),
    );
  }

  Widget secao(String titulo, List<Map<String, dynamic>> lista) {
    if (lista.isEmpty) return SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(12, 14, 12, 6),
        child: Row(children: [
          Container(width: 4, height: 16, color: Color(0xFFE50914)),
          SizedBox(width: 8),
          Text(titulo, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
        ]),
      ),
      SizedBox(height: widget.isTV ? 200 : 170, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12), itemCount: lista.length, itemBuilder: (c, i) => cardCapa(lista[i], larg: widget.isTV ? 140 : 118))),
    ]);
  }

  @override

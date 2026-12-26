import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dados_instantaneos.dart';
import 'tv_garden_view.dart';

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
  String subGeneroSelecionado = 'Destaques';

  final List<Map<String, String>> generosFilmes = [
    {'nome': 'Destaques', 'busca': ''},
    {'nome': 'Acao & Crimes', 'busca': 'filme completo dublado acao'},
    {'nome': 'Romance', 'busca': 'filme completo dublado romance'},
    {'nome': 'Ficcao & Fantasia', 'busca': 'filme completo dublado ficcao cientifica'},
    {'nome': 'Terror & Suspense', 'busca': 'filme completo dublado terror suspense'},
    {'nome': 'Comedia', 'busca': 'filme completo dublado comedia'},
    {'nome': 'Desenhos & Infantil', 'busca': 'filme completo dublado desenho animacao'},
  ];

  final List<Map<String, String>> generosSeries = [
    {'nome': 'Destaques', 'busca': ''},
    {'nome': 'Series Coreanas', 'busca': 'dorama coreano completo dublado'},
    {'nome': 'Series Acao', 'busca': 'serie completa dublada em portugues acao'},
    {'nome': 'Series Romance', 'busca': 'serie completa dublada em portugues romance'},
    {'nome': 'Series Ficcao', 'busca': 'serie completa dublada em portugues ficcao'},
    {'nome': 'Novelas & Dramas', 'busca': 'novela completa dublada em portugues'},
  ];

  @override
  void initState() {
    super.initState();
    itensLocais.addAll(obterItensInstantaneos());
    buscarCanaisAbertos();
  }

  Future<void> buscarCanaisAbertos() async {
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
              itensLocais.add({'titulo': nome, 'categoria': 'TV Aberta', 'genero': 'TV Aberta', 'local': 'Brasil Estados Locais', 'idioma': 'Dublado', 'capa_url': logo, 'stream_url': link});
              c++;
              if (c >= 45) break;
            }
          }
        }
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  void abrirAcervoInfinito(String termoBusca, String tituloTela) {
    final q = Uri.encodeComponent(termoBusca);
    final urlYt = 'https://m.youtube' + '.com/results?search_query=$q';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (c) => Scaffold(
          appBar: AppBar(title: Text(tituloTela), backgroundColor: Colors.black),
          body: TvGardenWidget(urlInicial: urlYt),
        ),
      ),
    );
  }

  Widget cardCapa(Map<String, dynamic> item, {double largura = 122}) {
    final isMusica = item['categoria'] == 'Musicas 24h';
    final imgFallback = 'https://img.youtube' + '.com/vi/M7lc1UVf-VE/hqdefault.jpg';
    final capa = (item['capa_url'] ?? '').toString().isNotEmpty ? item['capa_url'] : imgFallback;

    return InkWell(
      onTap: () => widget.onClicarItem(item),
      child: Container(
        width: largura,
        margin: EdgeInsets.only(right: 10),
        decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
              child: Stack(fit: StackFit.expand, children: [
                Image.network(capa, fit: BoxFit.cover, errorBuilder: (c, e, s) => Container(color: Color(0xFF1E2433), child: Icon(isMusica ? Icons.headphones : Icons.movie, size: 38, color: Color(0xFFE50914)))),
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(4)),
                    child: Text(item['idioma'] ?? 'HD', style: TextStyle(fontSize: 9, color: Colors.amber, fontWeight: FontWeight.bold)),
                  ),
                ),
              ]),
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

  Widget secaoHorizontal(String titulo, List<Map<String, dynamic>> lista, {String? termoVerMais}) {
    if (lista.isEmpty) return SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Container(width: 4, height: 16, color: Color(0xFFE50914)),
            SizedBox(width: 8),
            Text(titulo, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white)),
          ]),
          if (termoVerMais != null)
            InkWell(
              onTap: () => abrirAcervoInfinito(termoVerMais, titulo),
              child: Text('Ver +1.000 >', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
            ),
        ]),
      ),
      SizedBox(
        height: widget.isTV ? 210 : 175,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 12),
          itemCount: lista.length,
          itemBuilder: (c, i) => cardCapa(lista[i], largura: widget.isTV ? 145 : 120),
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('catalogo_v6').snapshots(),
      builder: (context, s) {
        final List<Map<String, dynamic>> todos = [...itensLocais];
        if (s.hasData) {
          for (var doc in s.data!.docs) {
            todos.add(doc.data() as Map<String, dynamic>);
          }
        }

        // Tela Inicial Organizada por Gêneros com botão "+1.000"
        if (widget.filtroCat == 'Todos' && widget.textoBusca.isEmpty && widget.filtroIdioma == 'Todos') {
          final acao = todos.where((m) => m['genero'] == 'Acao & Crimes').toList();
          final coreanas = todos.where((m) => m['genero'] == 'Series Coreanas').toList();
          final ficcao = todos.where((m) => m['genero'] == 'Ficcao & Fantasia').toList();
          final series = todos.where((m) => m['categoria'] == 'Series' && m['genero'] != 'Series Coreanas').toList();
          final tvs = todos.where((m) => m['categoria'] == 'TV Aberta' || m['categoria'] == 'TV Fechada').toList();
          final musicas = todos.where((m) => m['categoria'] == 'Musicas 24h').toList();

          return ListView(padding: EdgeInsets.only(bottom: 20), children: [
            secaoHorizontal('Acao, Crimes & Aventuras', acao, termoVerMais: 'filme completo dublado acao'),
            secaoHorizontal('Series Coreanas em Alta (Doramas)', coreanas, termoVerMais: 'dorama coreano completo dublado'),
            secaoHorizontal('Ficcao Cientifica & Fantasia', ficcao, termoVerMais: 'filme completo dublado ficcao cientifica'),
            secaoHorizontal('Series Completas Dubladas', series, termoVerMais: 'serie completa dublada em portugues'),
            secaoHorizontal('TV Aberta Local & Nacional', tvs),
            secaoHorizontal('Radios & Musicas 24h', musicas),
          ]);
        }

        final isFilmesOuSeries = widget.filtroCat == 'Filmes' || widget.filtroCat == 'Series';
        final listaGeneros = widget.filtroCat == 'Filmes' ? generosFilmes : generosSeries;

        final filtrados = todos.where((m) {
          final titulo = (m['titulo'] ?? '').toString().toLowerCase();
          final local = (m['local'] ?? '').toString().toLowerCase();
          final cat = (m['categoria'] ?? '').toString();
          final idioma = (m['idioma'] ?? 'Dublado').toString();
          return (widget.filtroCat == 'Todos' || cat == widget.filtroCat) &&
              (widget.filtroIdioma == 'Todos' || idioma == widget.filtroIdioma) &&
              (widget.textoBusca.isEmpty || titulo.contains(widget.textoBusca) || local.contains(widget.textoBusca));
        }).toList();

        return Column(children: [
          // Menu de Sub-Gêneros quando clicar em Filmes ou Séries (Ação, Romance, Ficção, Coreanas, etc.)
          if (isFilmesOuSeries)
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                itemCount: listaGeneros.length,
                itemBuilder: (c, i) {

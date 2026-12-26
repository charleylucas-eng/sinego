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
  String subGenero = 'Destaques';

  final generosFilmes = [
    {'nome': 'Destaques', 'busca': ''},
    {'nome': 'Acao & Crimes', 'busca': 'filme completo dublado acao'},
    {'nome': 'Romance', 'busca': 'filme completo dublado romance'},
    {'nome': 'Ficcao', 'busca': 'filme completo dublado ficcao cientifica'},
    {'nome': 'Terror', 'busca': 'filme completo dublado terror'},
    {'nome': 'Comedia', 'busca': 'filme completo dublado comedia'},
  ];

  final generosSeries = [
    {'nome': 'Destaques', 'busca': ''},
    {'nome': 'Series Coreanas', 'busca': 'dorama coreano completo dublado'},
    {'nome': 'Series Acao', 'busca': 'serie completa dublada em portugues acao'},
    {'nome': 'Series Romance', 'busca': 'serie completa dublada em portugues romance'},
    {'nome': 'Novelas', 'busca': 'novela completa dublada em portugues'},
  ];

  @override
  void initState() {
    super.initState();
    itensLocais.addAll(obterItensInstantaneos());
    buscarCanais();
  }

  Future<void> buscarCanais() async {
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
              itensLocais.add({'titulo': nome, 'categoria': 'TV Aberta', 'genero': 'TV Aberta', 'local': 'Brasil Estados Locais', 'idioma': 'Dublado', 'capa_url': logo, 'stream_url': link});
              if (++c >= 40) break;
            }
          }
        }
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  void abrirAcervo(String termo, String titulo) {
    final q = Uri.encodeComponent(termo);
    final url = 'https://m.youtube' + '.com/results?search_query=$q';
    Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(appBar: AppBar(title: Text(titulo)), body: TvGardenWidget(urlInicial: url))));
  }

  Widget cardCapa(Map<String, dynamic> item, {double larg = 120}) {
    final fallback = 'https://img.youtube' + '.com/vi/-KhV4UBkD5w/hqdefault.jpg';
    final capa = (item['capa_url'] ?? '').toString().isNotEmpty ? item['capa_url'] : fallback;
    return InkWell(
      onTap: () => widget.onClicarItem(item),
      child: Container(
        width: larg,
        margin: EdgeInsets.only(right: 10),
        decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: ClipRRect(borderRadius: BorderRadius.vertical(top: Radius.circular(8)), child: Image.network(capa, fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(Icons.movie, size: 36, color: Color(0xFFE50914))))),
          Padding(padding: EdgeInsets.all(6), child: Text(item['titulo'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
        ]),
      ),
    );
  }

  Widget secao(String titulo, List<Map<String, dynamic>> lista, {String? busca}) {
    if (lista.isEmpty) return SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: EdgeInsets.fromLTRB(12, 12, 12, 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(titulo, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          if (busca != null) InkWell(onTap: () => abrirAcervo(busca, titulo), child: Text('Ver +1.000 >', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold))),
        ]),
      ),
      SizedBox(height: widget.isTV ? 200 : 170, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12), itemCount: lista.length, itemBuilder: (c, i) => cardCapa(lista[i], larg: widget.isTV ? 140 : 118))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('catalogo_v6').snapshots(),
      builder: (context, s) {
        final todos = [...itensLocais, if (s.hasData) ...s.data!.docs.map((d) => d.data() as Map<String, dynamic>)];

        if (widget.filtroCat == 'Todos' && widget.textoBusca.isEmpty && widget.filtroIdioma == 'Todos') {
          return ListView(padding: EdgeInsets.only(bottom: 20), children: [
            secao('Filmes Mais Assistidos (Acao & Crimes)', todos.where((m) => m['genero'] == 'Acao & Crimes').toList(), busca: 'filme completo dublado acao'),
            secao('Series Coreanas em Alta (Doramas)', todos.where((m) => m['genero'] == 'Series Coreanas').toList(), busca: 'dorama coreano completo dublado'),
            secao('Ficcao Cientifica & Fantasia', todos.where((m) => m['genero'] == 'Ficcao & Fantasia').toList(), busca: 'filme completo dublado ficcao cientifica'),
            secao('TV Aberta Local & Nacional', todos.where((m) => m['categoria'] == 'TV Aberta').toList()),
            secao('Radios & Musicas 24h', todos.where((m) => m['categoria'] == 'Musicas 24h').toList()),
          ]);
        }

        final isFS = widget.filtroCat == 'Filmes' || widget.filtroCat == 'Series';
        final gens = widget.filtroCat == 'Filmes' ? generosFilmes : generosSeries;
        final filtrados = todos.where((m) => (widget.filtroCat == 'Todos' || m['categoria'] == widget.filtroCat) && (widget.filtroIdioma == 'Todos' || m['idioma'] == widget.filtroIdioma) && (widget.textoBusca.isEmpty || (m['titulo'] ?? '').toString().toLowerCase().contains(widget.textoBusca) || (m['local'] ?? '').toString().toLowerCase().contains(widget.textoBusca))).toList();

        return Column(children: [
          if (isFS)
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                itemCount: gens.length,
                itemBuilder: (c, i) => Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: ActionChip(
                    backgroundColor: subGenero == gens[i]['nome'] ? Colors.amber : Color(0xFF1E2433),
                    label: Text(gens[i]['nome']!, style: TextStyle(color: subGenero == gens[i]['nome'] ? Colors.black : Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      setState(() => subGenero = gens[i]['nome']!);
                      if (gens[i]['busca']!.isNotEmpty) abrirAcervo(gens[i]['busca']!, '${widget.filtroCat}: ${gens[i]['nome']}');
                    },
                  ),
                ),
              ),
            ),
          if (widget.textoBusca.isNotEmpty)
            Padding(
              padding: EdgeInsets.all(8),
              child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)), onPressed: () => abrirAcervo('${widget.textoBusca} completo dublado', widget.textoBusca), child: Text('Buscar "${widget.textoBusca}" em Milhares de Filmes/Series')),
            ),
          Expanded(
            child: GridView.builder(
              padding: EdgeInsets.all(10),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: widget.isWatch ? 2 : (widget.isTV ? 5 : 3), childAspectRatio: 0.68, crossAxisSpacing: 8, mainAxisSpacing: 8),
              itemCount: filtrados.length,
              itemBuilder: (c, i) => cardCapa(filtrados[i]),
            ),
          ),
        ]);
      },
    );
  }
}

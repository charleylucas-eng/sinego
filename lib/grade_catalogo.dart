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
          itemBuilder: (c, i) => cardCapa(lista[i], largura: widget.isTV ? 145 : 120),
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

        // Tela Inicial Organizada por Gêneros (Estilo Oldflix / YouCine)
        if (widget.filtroCat == 'Todos' && widget.textoBusca.isEmpty && widget.filtroIdioma == 'Todos') {
          final acao = todos.where((m) => m['genero'] == 'Acao & Crimes').toList();
          final coreanas = todos.where((m) => m['genero'] == 'Series Coreanas').toList();
          final ficcao = todos.where((m) => m['genero'] == 'Ficcao & Fantasia').toList();
          final series = todos.where((m) => m['categoria'] == 'Series' && m['genero'] != 'Series Coreanas').toList();
          final tvs = todos.where((m) => m['categoria'] == 'TV Aberta' || m['categoria'] == 'TV Fechada').toList();
          final musicas = todos.where((m) => m['categoria'] == 'Musicas 24h').toList();

          return ListView(padding: EdgeInsets.only(bottom: 20), children: [
            secaoHorizontal('Acao, Crimes & Aventuras', acao),
            secaoHorizontal('Series Coreanas em Alta (Doramas)', coreanas),
            secaoHorizontal('Ficcao Cientifica, Fantasia & Classicos', ficcao),
            secaoHorizontal('Series Completas', series),
            secaoHorizontal('TV Aberta Local & Nacional', tvs),
            secaoHorizontal('Radios & Musicas 24h', musicas),
          ]);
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

        return Column(children: [
          if (widget.textoBusca.isNotEmpty)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(38)),
                onPressed: () {
                  final q = Uri.encodeComponent('${widget.textoBusca} filme completo dublado');
                  final urlYt = 'https://m.youtube' + '.com/results?search_query=$q';
                  Navigator.push(context, MaterialPageRoute(builder: (c) => Scaffold(appBar: AppBar(title: Text('Acervo: ${widget.textoBusca}')), body: TvGardenWidget(urlInicial: urlYt))));
                },
                icon: Icon(Icons.play_circle_fill),
                label: Text('Buscar "${widget.textoBusca}" no Acervo Completo'),
              ),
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

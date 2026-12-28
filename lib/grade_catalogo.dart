import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'dados_instantaneos.dart';
import 'detalhes_item.dart';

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
  final generosFilmes = ['Todos', 'Acao & Crimes', 'Romance & Drama', 'Ficcao & Fantasia', 'Terror & Suspense', 'Comedia'];
  final generosSeries = ['Todos', 'Series Coreanas', 'Series em Alta', 'Acao & Crimes', 'Romance & Drama'];

  @override
  void initState() {
    super.initState();
    itensLocais.addAll(obterItensInstantaneos());
    carregarGradeGigante();
    carregarCanaisAbertos();
  }

  Future<void> carregarGradeGigante() async {
    for (var termo in ['korean', 'drama', 'love']) {
      try {
        final resKr = await http.get(Uri.https('api.tvmaze' + '.com', '/search/shows', {'q': termo}));
        if (resKr.statusCode == 200) {
          for (var item in jsonDecode(resKr.body)) {
            final show = item['show'];
            final nome = (show['name'] ?? 'Dorama').toString();
            final img = show['image'] != null ? (show['image']['medium'] ?? '') : '';
            final lang = (show['language'] ?? '').toString();
            if (img.toString().isNotEmpty && (termo == 'korean' || lang == 'Korean' || lang == 'Japanese')) {
              final q = Uri.encodeComponent(nome);
              itensLocais.add({'titulo': nome, 'categoria': 'Series', 'genero': 'Series Coreanas', 'local': 'Dorama Asiatico • HD', 'idioma': 'Legendado', 'sinopse': (show['summary'] ?? 'Dorama disponivel no SineGo.').toString().replaceAll(RegExp(r'<[^>]*>'), ''), 'capa_url': img, 'stream_url': 'PORTAL:https://pluto' + '.tv/br/search/details/$q'});
            }
          }
        }
      } catch (_) {}
    }

    for (int pg = 0; pg <= 1; pg++) {
      try {
        final resShows = await http.get(Uri.https('api.tvmaze' + '.com', '/shows', {'page': '$pg'}));
        if (resShows.statusCode == 200) {
          final List shows = jsonDecode(resShows.body);
          for (int i = 0; i < shows.length && i < 80; i++) {
            final show = shows[i];
            final nome = (show['name'] ?? 'SineGo').toString();
            final img = show['image'] != null ? (show['image']['medium'] ?? '') : '';
            final gens = (show['genres'] as List?)?.join(', ') ?? '';
            if (img.toString().isEmpty) continue;
            String gen = 'Acao & Crimes';
            if (gens.contains('Romance') || gens.contains('Drama')) gen = 'Romance & Drama';
            else if (gens.contains('Science-Fiction') || gens.contains('Fantasy') || gens.contains('Anime')) gen = 'Ficcao & Fantasia';
            else if (gens.contains('Horror') || gens.contains('Thriller') || gens.contains('Mystery')) gen = 'Terror & Suspense';
            else if (gens.contains('Comedy') || gens.contains('Family')) gen = 'Comedia';
            final q = Uri.encodeComponent(nome);
            final link = (i % 3 == 0) ? ('PORTAL:https://watch.plex' + '.tv/search?q=$q') : ('PORTAL:https://pluto' + '.tv/br/search/details/$q');
            itensLocais.add({'titulo': nome, 'categoria': i % 2 == 0 ? 'Series' : 'Filmes', 'genero': gen, 'local': '$gens • HD', 'idioma': i % 3 == 0 ? 'Legendado' : 'Dublado', 'sinopse': (show['summary'] ?? 'Titulo em alta.').toString().replaceAll(RegExp(r'<[^>]*>'), ''), 'capa_url': img, 'stream_url': link});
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
              itensLocais.add({'titulo': nome, 'categoria': 'TV Aberta', 'genero': 'TV Aberta', 'local': 'Brasil Estados Locais', 'idioma': 'Dublado', 'sinopse': 'Ao vivo.', 'capa_url': logo, 'stream_url': link});
              if (++c >= 60) break;
            }
          }
        }
        if (mounted) setState(() {});
      }
    } catch (_) {}
  }

  Widget bannerHero(Map<String, dynamic> destaque) {
    return InkWell(
      focusColor: Color(0xFFE50914).withOpacity(0.4),
      onTap: () => mostrarDetalhesItem(context, destaque, widget.onClicarItem),
      child: Container(
        height: widget.isTV ? 230 : 185,
        margin: EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          image: DecorationImage(image: AssetImage('assets/logo.png'), fit: BoxFit.cover),
          boxShadow: [BoxShadow(color: Color(0xFFE50914).withOpacity(0.35), blurRadius: 12)],
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.92)]),
          ),
          padding: EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Color(0xFFE50914), borderRadius: BorderRadius.circular(4)), child: Text('DESTAQUE SINEGO • 5 DIAS GRATIS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
                SizedBox(height: 4),
                Text(destaque['titulo'] ?? 'SineGo Cinema & TV', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              ]),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
              onPressed: () => mostrarDetalhesItem(context, destaque, widget.onClicarItem),
              icon: Icon(Icons.play_arrow),
              label: Text('Assistir', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget cardCapa(Map<String, dynamic> item, {double larg = 118}) {
    final capa = (item['capa_url'] ?? '').toString();
    return InkWell(
      focusColor: Color(0xFFE50914).withOpacity(0.5),
      onTap: () => mostrarDetalhesItem(context, item, widget.onClicarItem),
      child: Container(
        width: larg,
        margin: EdgeInsets.only(right: 10),
        decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: ClipRRect(borderRadius: BorderRadius.vertical(top: Radius.circular(8)), child: capa.isNotEmpty ? Image.network(capa, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/logo.png', fit: BoxFit.cover)) : Image.asset('assets/logo.png', fit: BoxFit.cover))),
          Padding(padding: EdgeInsets.all(6), child: Text(item['titulo'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
        ]),
      ),
    );
  }

  Widget secao(String titulo, List<Map<String, dynamic>> lista) {
    if (lista.isEmpty) return SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: EdgeInsets.fromLTRB(12, 14, 12, 6), child: Row(children: [Container(width: 4, height: 16, color: Color(0xFFE50914)), SizedBox(width: 8), Text(titulo, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))])),
      SizedBox(height: widget.isTV ? 200 : 170, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 12), itemCount: lista.length, itemBuilder: (c, i) => cardCapa(lista[i], larg: widget.isTV ? 140 : 118))),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('catalogo_v6').snapshots(),
      builder: (context, s) {
        final todos = [if (s.hasData) ...s.data!.docs.map((d) => d.data() as Map<String, dynamic>), ...itensLocais];
        if (widget.filtroCat == 'Todos' && widget.textoBusca.isEmpty && widget.filtroIdioma == 'Todos') {
          return ListView(padding: EdgeInsets.only(bottom: 24), children: [
            if (!widget.isWatch && todos.isNotEmpty) bannerHero(todos[0]),
            secao('Acao, Crimes & Aventuras', todos.where((m) => m['genero'] == 'Acao & Crimes').toList()),
            secao('Series Coreanas & Doramas em Alta', todos.where((m) => m['genero'] == 'Series Coreanas').toList()),
            secao('Romance & Dramas Mais Assistidos', todos.where((m) => m['genero'] == 'Romance & Drama').toList()),

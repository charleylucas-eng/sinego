import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dados_instantaneos.dart';
import 'detalhes_item.dart';
import 'busca_catalogo.dart';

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
    buscarAcervoCompletoOnline().then((novos) {
      if (mounted) setState(() => itensLocais.addAll(novos));
    });
  }

  Widget bannerHero(Map<String, dynamic> destaque) {
    return InkWell(
      focusColor: Color(0xFFE50914).withOpacity(0.4),
      onTap: () => mostrarDetalhesItem(context, destaque, widget.onClicarItem),
      child: Container(
        height: widget.isTV ? 220 : 180,
        margin: EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), image: DecorationImage(image: AssetImage('assets/logo.png'), fit: BoxFit.cover)),
        child: Container(
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.92)])),
          padding: EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: Color(0xFFE50914), borderRadius: BorderRadius.circular(4)), child: Text('DESTAQUE SINEGO • 5 DIAS GRATIS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold))),
              SizedBox(height: 4),
              Text(destaque['titulo'] ?? 'SineGo', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            ])),
            ElevatedButton.icon(style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black), onPressed: () => mostrarDetalhesItem(context, destaque, widget.onClicarItem), icon: Icon(Icons.play_arrow), label: Text('Assistir', style: TextStyle(fontWeight: FontWeight.bold))),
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
            secao('Esportes Ao Vivo (Futebol, Estadual & Mundial)', todos.where((m) => m['categoria'] == 'Esportes').toList()),
            secao('Acao, Crimes & Aventuras', todos.where((m) => m['genero'] == 'Acao & Crimes').toList()),
            secao('Series Coreanas & Doramas em Alta', todos.where((m) => m['genero'] == 'Series Coreanas').toList()),
            secao('Romance & Dramas Mais Assistidos', todos.where((m) => m['genero'] == 'Romance & Drama').toList()),
            secao('Ficcao Cientifica, Fantasia & Animes', todos.where((m) => m['genero'] == 'Ficcao & Fantasia').toList()),
            secao('Terror, Suspense & Misterio', todos.where((m) => m['genero'] == 'Terror & Suspense').toList()),
            secao('Comedia & Familia', todos.where((m) => m['genero'] == 'Comedia').toList()),
            secao('TV Aberta Local & Nacional', todos.where((m) => m['categoria'] == 'TV Aberta').toList()),
            secao('Radios & Musicas 24h', todos.where((m) => m['categoria'] == 'Musicas 24h').toList()),
          ]);
        }
        final isFS = widget.filtroCat == 'Filmes' || widget.filtroCat == 'Series';
        final gens = widget.filtroCat == 'Filmes' ? generosFilmes : generosSeries;
        final filtrados = todos.where((m) => (widget.filtroCat == 'Todos' || m['categoria'] == widget.filtroCat) && (!isFS || subGenero == 'Todos' || m['genero'] == subGenero) && (widget.filtroIdioma == 'Todos' || m['idioma'] == widget.filtroIdioma) && (widget.textoBusca.isEmpty || (m['titulo'] ?? '').toString().toLowerCase().contains(widget.textoBusca) || (m['local'] ?? '').toString().toLowerCase().contains(widget.textoBusca))).toList();
        return Column(children: [
          if (isFS)
            SizedBox(height: 44, child: ListView.builder(scrollDirection: Axis.horizontal, padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), itemCount: gens.length, itemBuilder: (c, i) => Padding(padding: EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(gens[i], style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)), selected: subGenero == gens[i], selectedColor: Colors.amber, onSelected: (_) => setState(() => subGenero = gens[i]))))),
          Expanded(child: GridView.builder(padding: EdgeInsets.all(10), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: widget.isWatch ? 2 : (widget.isTV ? 5 : 3), childAspectRatio: 0.68, crossAxisSpacing: 8, mainAxisSpacing: 8), itemCount: filtrados.length, itemBuilder: (c, i) => cardCapa(filtrados[i]))),
        ]);
      },
    );
  }
}

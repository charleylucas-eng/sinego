import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class GradeCatalogoWidget extends StatelessWidget {
  final String filtroCat;
  final String filtroIdioma;
  final String textoBusca;
  final bool isWatch;
  final bool isTV;
  final Function(Map<String, dynamic>) onClicarItem;

  GradeCatalogoWidget({
    required this.filtroCat,
    required this.filtroIdioma,
    required this.textoBusca,
    required this.isWatch,
    required this.isTV,
    required this.onClicarItem,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('catalogo_v4').snapshots(),
      builder: (context, s) {
        if (s.hasError) return Center(child: Text('Verifique as regras do Firestore.'));
        if (!s.hasData) return Center(child: CircularProgressIndicator());

        final filtrados = s.data!.docs.where((doc) {
          final m = doc.data() as Map<String, dynamic>;
          final titulo = (m['titulo'] ?? '').toString().toLowerCase();
          final local = (m['local'] ?? '').toString().toLowerCase();
          final cat = (m['categoria'] ?? '').toString();
          final idioma = (m['idioma'] ?? 'Dublado').toString();

          final bateCat = filtroCat == 'Todos' || cat == filtroCat;
          final bateIdioma = filtroIdioma == 'Todos' || idioma == filtroIdioma;
          final bateBusca = textoBusca.isEmpty || titulo.contains(textoBusca) || local.contains(textoBusca);
          return bateCat && bateIdioma && bateBusca;
        }).toList();

        if (filtrados.isEmpty) return Center(child: Text('Carregando catalogo...'));

        return GridView.builder(
          padding: EdgeInsets.all(10),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isWatch ? 2 : (isTV ? 5 : 3),
            childAspectRatio: 0.68,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: filtrados.length,
          itemBuilder: (c, i) {
            final item = filtrados[i].data() as Map<String, dynamic>;
            return InkWell(
              onTap: () => onClicarItem(item),
              child: Container(
                decoration: BoxDecoration(color: Color(0xFF151922), borderRadius: BorderRadius.circular(8)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                      child: (item['capa_url'] ?? '').toString().isNotEmpty
                          ? Image.network(item['capa_url'], fit: BoxFit.cover, errorBuilder: (c, e, s) => Icon(Icons.play_circle_outline, size: 40, color: Colors.white54))
                          : Icon(Icons.radio, size: 40, color: Color(0xFFE50914)),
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

import 'package:flutter/material.dart';

bool ehConteudoAdulto(Map<String, dynamic> item) {
  final texto = '${item['titulo']} ${item['genero']} ${item['local']} ${item['categoria']}'.toLowerCase();
  return texto.contains('+18') || texto.contains('adulto') || texto.contains('erot') || texto.contains('xxx');
}

void mostrarDetalhesItem(BuildContext context, Map<String, dynamic> item, Function(Map<String, dynamic>) onAssistir) {
  if (ehConteudoAdulto(item)) {
    final anoCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (d) => AlertDialog(
        backgroundColor: Color(0xFF141821),
        title: Row(children: [Icon(Icons.warning_amber_rounded, color: Colors.red), SizedBox(width: 8), Text('Conteudo +18')]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Este conteudo e restrito para maiores de 18 anos. Informe seu ano de nascimento para continuar:'),
          SizedBox(height: 12),
          TextField(controller: anoCtrl, keyboardType: TextInputType.number, maxLength: 4, decoration: InputDecoration(labelText: 'Ano de Nascimento (ex: 1995)', border: OutlineInputBorder())),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)),
            onPressed: () {
              final ano = int.tryParse(anoCtrl.text.trim()) ?? 2026;
              if (DateTime.now().year - ano >= 18) {
                Navigator.pop(d);
                onAssistir(item);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.red, content: Text('Acesso bloqueado para menores de 18 anos.')));
              }
            },
            child: Text('Confirmar Maioridade'),
          ),
        ],
      ),
    );
    return;
  }

  if (item['categoria'] == 'TV Aberta' || item['categoria'] == 'Musicas 24h') {
    onAssistir(item);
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
            child: Image.network(item['capa_url'] ?? '', width: 90, height: 130, fit: BoxFit.cover, errorBuilder: (c, e, s) => Image.asset('assets/logo.png', width: 90, height: 130, fit: BoxFit.cover)),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item['titulo'] ?? '', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text('${item['genero'] ?? item['categoria']} • ${item['idioma'] ?? 'HD'}', style: TextStyle(color: Colors.amber, fontSize: 12, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(item['sinopse'] ?? 'Disponivel em HD no SineGo.', maxLines: 4, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.white70, fontSize: 12)),
            ]),
          ),
        ]),
        SizedBox(height: 16),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914), minimumSize: Size.fromHeight(46)),
          onPressed: () {
            Navigator.pop(c);
            onAssistir(item);
          },
          icon: Icon(Icons.play_arrow),
          label: Text('ASSISTIR AGORA', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ]),
    ),
  );
}

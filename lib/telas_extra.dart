import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class EngrenagemConfigScreen extends StatefulWidget {
  @override
  State<EngrenagemConfigScreen> createState() => _EngrenagemConfigScreenState();
}

class _EngrenagemConfigScreenState extends State<EngrenagemConfigScreen> {
  final pixCtrl = TextEditingController();
  final tokenCtrl = TextEditingController();
  final cEssCtrl = TextEditingController();
  final cCompCtrl = TextEditingController();
  final eM = TextEditingController();
  final cM = TextEditingController();

  @override
  void initState() {
    super.initState();
    FirebaseFirestore.instance.collection('config_adm').doc('geral').get().then((d) {
      if (d.exists) {
        final m = d.data()!;
        pixCtrl.text = m['pix_chave'] ?? '';
        tokenCtrl.text = m['mp_access_token'] ?? '';
        cEssCtrl.text = '${m['custo_fornecedor_essencial'] ?? 0.0}';
        cCompCtrl.text = '${m['custo_fornecedor_completo'] ?? 0.0}';
        eM.text = '${m['essencial_mensal'] ?? 12.99}';
        cM.text = '${m['completo_mensal'] ?? 39.90}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Engrenagem ADM')),
      body: ListView(padding: EdgeInsets.all(16), children: [
        TextField(controller: pixCtrl, decoration: InputDecoration(labelText: 'Sua Chave PIX')),
        TextField(controller: tokenCtrl, decoration: InputDecoration(labelText: 'Access Token Mercado Pago')),
        TextField(controller: cEssCtrl, decoration: InputDecoration(labelText: 'Custo Login Fornecedor Essencial')),
        TextField(controller: cCompCtrl, decoration: InputDecoration(labelText: 'Custo Login Fornecedor Completo')),
        TextField(controller: eM, decoration: InputDecoration(labelText: 'Preco Mensal Essencial')),
        TextField(controller: cM, decoration: InputDecoration(labelText: 'Preco Mensal Completo')),
        SizedBox(height: 16),
        ElevatedButton(
          onPressed: () async {
            await FirebaseFirestore.instance.collection('config_adm').doc('geral').update({
              'pix_chave': pixCtrl.text.trim(),
              'mp_access_token': tokenCtrl.text.trim(),
              'custo_fornecedor_essencial': double.tryParse(cEssCtrl.text) ?? 0.0,
              'custo_fornecedor_completo': double.tryParse(cCompCtrl.text) ?? 0.0,
              'essencial_mensal': double.tryParse(eM.text) ?? 12.99,
              'completo_mensal': double.tryParse(cM.text) ?? 39.90,
            });
            if (mounted) Navigator.pop(context);
          },
          child: Text('Salvar'),
        ),
      ]),
    );
  }
}

class ImportarCatalogoScreen extends StatefulWidget {
  @override
  State<ImportarCatalogoScreen> createState() => _ImportarCatalogoScreenState();
}

class _ImportarCatalogoScreenState extends State<ImportarCatalogoScreen> {
  final tituloCtrl = TextEditingController();
  final capaCtrl = TextEditingController();
  final streamCtrl = TextEditingController();
  String cat = 'Filmes';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Adicionar Conteudo')),
      body: ListView(padding: EdgeInsets.all(16), children: [
        TextField(controller: tituloCtrl, decoration: InputDecoration(labelText: 'Titulo')),
        DropdownButton<String>(
          value: cat,
          items: ['Filmes', 'Series', 'TV Aberta', 'Lancamentos', 'TV Fechada', 'Jogos e Lutas']
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) => setState(() => cat = v!),
        ),
        TextField(controller: capaCtrl, decoration: InputDecoration(labelText: 'URL da Capa')),
        TextField(controller: streamCtrl, decoration: InputDecoration(labelText: 'URL do Stream (.m3u8/.mp4)')),
        ElevatedButton(
          onPressed: () async {
            await FirebaseFirestore.instance.collection('catalogo').add({
              'titulo': tituloCtrl.text.trim(),
              'categoria': cat,
              'capa_url': capaCtrl.text.trim(),
              'stream_url': streamCtrl.text.trim(),
            });
            if (mounted) Navigator.pop(context);
          },
          child: Text('Publicar'),
        ),
      ]),
    );
  }
}

class PlayerScreen extends StatefulWidget {
  final String titulo;
  final String streamUrl;
  PlayerScreen({required this.titulo, required this.streamUrl});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late VideoPlayerController vCtrl;
  ChewieController? cCtrl;

  @override
  void initState() {
    super.initState();
    vCtrl = VideoPlayerController.networkUrl(Uri.parse(widget.streamUrl))
      ..initialize().then((_) => setState(() => cCtrl = ChewieController(videoPlayerController: vCtrl, autoPlay: true)));
  }

  @override
  void dispose() {
    vCtrl.dispose();
    cCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.titulo)),
      body: Center(child: cCtrl != null ? Chewie(controller: cCtrl!) : CircularProgressIndicator()),
    );
  }
}

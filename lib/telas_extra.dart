import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:webview_flutter/webview_flutter.dart';

String? extrairIdYoutube(String url) {
  final reg = RegExp(r'(?:v=|\/)([0-9A-Za-z_-]{11}).*');
  final match = reg.firstMatch(url);
  if (url.contains('youtu') && match != null) {
    return match.group(1);
  }
  return null;
}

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
  final localCtrl = TextEditingController();
  final capaCtrl = TextEditingController();
  final streamCtrl = TextEditingController();
  String cat = 'Filmes';
  String idioma = 'Dublado';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Adicionar Filme, Serie ou Canal')),
      body: ListView(padding: EdgeInsets.all(16), children: [
        TextField(controller: tituloCtrl, decoration: InputDecoration(labelText: 'Titulo do Filme / Serie / Canal')),
        TextField(controller: localCtrl, decoration: InputDecoration(labelText: 'Genero ou Cidade/Estado')),
        DropdownButton<String>(
          value: cat,
          items: ['Filmes', 'Series', 'TV Aberta', 'Musicas 24h', 'Lancamentos', 'TV Fechada']
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) => setState(() => cat = v!),
        ),
        DropdownButton<String>(
          value: idioma,
          items: ['Dublado', 'Legendado'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => idioma = v!),
        ),
        TextField(controller: capaCtrl, decoration: InputDecoration(labelText: 'URL da Capa (Opcional para YouTube)')),
        TextField(controller: streamCtrl, decoration: InputDecoration(labelText: 'Link YouTube, .m3u8 ou .mp4')),
        SizedBox(height: 14),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)),
          onPressed: () async {
            final link = streamCtrl.text.trim();
            String capa = capaCtrl.text.trim();
            final ytId = extrairIdYoutube(link);
            if (capa.isEmpty && ytId != null) {
              capa = 'https://img.youtube' + '.com/vi/$ytId/hqdefault.jpg';
            }
            await FirebaseFirestore.instance.collection('catalogo_v5').add({
              'titulo': tituloCtrl.text.trim(),
              'local': localCtrl.text.trim().isEmpty ? cat : localCtrl.text.trim(),
              'categoria': cat,
              'idioma': idioma,
              'capa_url': capa,
              'stream_url': link,
            });
            if (mounted) Navigator.pop(context);
          },
          child: Text('Publicar no SineGo'),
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
  VideoPlayerController? vCtrl;
  ChewieController? cCtrl;
  WebViewController? webCtrl;
  String erroVideo = '';

  @override
  void initState() {
    super.initState();
    final ytId = extrairIdYoutube(widget.streamUrl);
    if (ytId != null) {
      final embedUrl = 'https://www.youtube' + '.com/embed/$ytId?autoplay=1';
      webCtrl = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..loadRequest(Uri.parse(embedUrl));
    } else {
      vCtrl = VideoPlayerController.networkUrl(Uri.parse(widget.streamUrl))
        ..initialize().then((_) {
          if (mounted) setState(() => cCtrl = ChewieController(videoPlayerController: vCtrl!, autoPlay: true));
        }).catchError((e) {
          if (mounted) setState(() => erroVideo = 'Sinal temporariamente indisponivel.');
        });
    }
  }

  @override
  void dispose() {
    vCtrl?.dispose();
    cCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text(widget.titulo), backgroundColor: Colors.black),
      body: Center(
        child: webCtrl != null
            ? WebViewWidget(controller: webCtrl!)
            : (erroVideo.isNotEmpty
                ? Text(erroVideo)
                : (cCtrl != null ? Chewie(controller: cCtrl!) : CircularProgressIndicator(color: Color(0xFFE50914)))),
      ),
    );
  }
}

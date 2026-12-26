import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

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
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)),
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
          child: Text('Salvar Configuracoes'),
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
        TextField(controller: localCtrl, decoration: InputDecoration(labelText: 'Genero ou Estado')),
        DropdownButton<String>(
          value: cat,
          items: ['Filmes', 'Series', 'TV Aberta', 'Musicas 24h', 'Lancamentos', 'TV Fechada'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => cat = v!),
        ),
        DropdownButton<String>(
          value: idioma,
          items: ['Dublado', 'Legendado'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => idioma = v!),
        ),
        TextField(controller: capaCtrl, decoration: InputDecoration(labelText: 'URL da Capa (.jpg / .png)')),
        TextField(controller: streamCtrl, decoration: InputDecoration(labelText: 'Link Direto (.mp4 / .m3u8)')),
        SizedBox(height: 14),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)),
          onPressed: () async {
            await FirebaseFirestore.instance.collection('catalogo_v6').add({
              'titulo': tituloCtrl.text.trim(),
              'local': localCtrl.text.trim().isEmpty ? cat : localCtrl.text.trim(),
              'categoria': cat,
              'idioma': idioma,
              'capa_url': capaCtrl.text.trim(),
              'stream_url': streamCtrl.text.trim(),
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
  String erroVideo = '';

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    vCtrl = VideoPlayerController.networkUrl(Uri.parse(widget.streamUrl))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {
            cCtrl = ChewieController(
              videoPlayerController: vCtrl!,
              autoPlay: true,
              looping: false,
              allowedScreenSleep: false,
              aspectRatio: vCtrl!.value.aspectRatio > 0 ? vCtrl!.value.aspectRatio : 16 / 9,
            );
          });
        }
      }).catchError((e) {
        if (mounted) setState(() => erroVideo = 'Sinal temporariamente indisponivel.');
      });
  }

  @override
  void dispose() {
    WakelockPlus.disable();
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
        child: erroVideo.isNotEmpty
            ? Text(erroVideo, style: TextStyle(color: Colors.white70))
            : (cCtrl != null ? Chewie(controller: cCtrl!) : CircularProgressIndicator(color: Color(0xFFE50914))),
      ),
    );
  }
}

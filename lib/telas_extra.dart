import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:http/http.dart' as http;
import 'tv_garden_view.dart';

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
  final m3uCtrl = TextEditingController();
  final tituloCtrl = TextEditingController();
  final generoCtrl = TextEditingController();
  final capaCtrl = TextEditingController();
  final streamCtrl = TextEditingController();
  String cat = 'Filmes';
  String idioma = 'Dublado';
  bool importando = false;

  Future<void> importarListaM3UCompleta() async {
    final url = m3uCtrl.text.trim();
    if (!url.startsWith('http')) return;
    setState(() => importando = true);
    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        final linhas = res.body.split('\n');
        final col = FirebaseFirestore.instance.collection('catalogo_v6');
        WriteBatch batch = FirebaseFirestore.instance.batch();
        int total = 0;
        int lote = 0;
        for (int i = 0; i < linhas.length - 1; i++) {
          if (linhas[i].startsWith('#EXTINF')) {
            final info = linhas[i];
            final link = linhas[i + 1].trim();
            if (link.startsWith('http')) {
              final nome = info.contains(',') ? info.split(',').last.trim() : 'Titulo SineGo';
              final logo = info.contains('tvg-logo="') ? info.split('tvg-logo="')[1].split('"')[0] : '';
              final grupo = info.contains('group-title="') ? info.split('group-title="')[1].split('"')[0] : 'Lancamentos';
              String catAuto = 'TV Fechada';
              if (link.endsWith('.mp4') || link.endsWith('.mkv') || grupo.toLowerCase().contains('filme')) catAuto = 'Filmes';
              else if (grupo.toLowerCase().contains('serie') || grupo.toLowerCase().contains('dorama')) catAuto = 'Series';
              batch.set(col.doc(), {'titulo': nome, 'categoria': catAuto, 'genero': grupo, 'local': '$grupo • HD', 'idioma': nome.toLowerCase().contains('leg') ? 'Legendado' : 'Dublado', 'sinopse': 'Disponivel em HD no SineGo.', 'capa_url': logo, 'stream_url': link});
              total++;
              if (++lote >= 400) { await batch.commit(); batch = FirebaseFirestore.instance.batch(); lote = 0; }
            }
          }
        }
        if (lote > 0) await batch.commit();
        if (mounted) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(backgroundColor: Colors.green, content: Text('$total itens importados!'))); Navigator.pop(context); }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e')));
    } finally {
      if (mounted) setState(() => importando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Importar Filmes, Series e Canais')),
      body: ListView(padding: EdgeInsets.all(16), children: [
        Text('1. Importacao em Massa via Lista M3U', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        TextField(controller: m3uCtrl, decoration: InputDecoration(labelText: 'URL da Lista M3U do Fornecedor')),
        SizedBox(height: 8),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.green), onPressed: importando ? null : importarListaM3UCompleta, child: Text(importando ? 'Importando...' : 'Importar Lista M3U Completa')),
        Divider(height: 28),
        Text('2. Adicionar Individual', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        TextField(controller: tituloCtrl, decoration: InputDecoration(labelText: 'Titulo')),
        TextField(controller: generoCtrl, decoration: InputDecoration(labelText: 'Genero')),
        DropdownButton<String>(value: cat, items: ['Filmes', 'Series', 'Lancamentos', 'TV Aberta', 'TV Fechada', 'Musicas 24h'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => cat = v!)),
        DropdownButton<String>(value: idioma, items: ['Dublado', 'Legendado'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => idioma = v!)),
        TextField(controller: capaCtrl, decoration: InputDecoration(labelText: 'URL da Capa')),
        TextField(controller: streamCtrl, decoration: InputDecoration(labelText: 'Link Direto (.mp4 / .m3u8)')),
        SizedBox(height: 12),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Color(0xFFE50914)), onPressed: () async { await FirebaseFirestore.instance.collection('catalogo_v6').add({'titulo': tituloCtrl.text.trim(), 'categoria': cat, 'genero': generoCtrl.text.trim().isEmpty ? 'Acao & Crimes' : generoCtrl.text.trim(), 'local': 'HD', 'idioma': idioma, 'sinopse': 'Disponivel em HD.', 'capa_url': capaCtrl.text.trim(), 'stream_url': streamCtrl.text.trim()}); if (mounted) Navigator.pop(context); }, child: Text('Publicar Agora')),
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
  bool usarPortal = false;
  String urlPortal = '';

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    if (widget.streamUrl.startsWith('PORTAL:')) {
      usarPortal = true;
      urlPortal = widget.streamUrl.replaceFirst('PORTAL:', '');
    } else {
      vCtrl = VideoPlayerController.networkUrl(Uri.parse(widget.streamUrl))
        ..initialize().then((_) {
          if (mounted) setState(() => cCtrl = ChewieController(videoPlayerController: vCtrl!, autoPlay: true, allowedScreenSleep: false));
        }).catchError((e) {
          if (mounted) {
            setState(() {
              usarPortal = true;
              urlPortal = 'https://pluto' + '.tv/br/on-demand';
            });
          }
        });
    }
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
      body: usarPortal
          ? TvGardenWidget(urlInicial: urlPortal)
          : Center(child: cCtrl != null ? Chewie(controller: cCtrl!) : CircularProgressIndicator(color: Color(0xFFE50914))),
    );
  }
}

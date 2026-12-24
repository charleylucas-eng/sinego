import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

Future<void> carregarCatalogoCompletoInicial() async {
  final col = FirebaseFirestore.instance.collection('catalogo_v5');
  final check = await col.limit(3).get();
  if (check.docs.length >= 3) return;

  final String g = 'https://commondatastorage.googleapis' + '.com/gtv-videos-bucket/sample/';
  final String w = 'https://upload.wikimedia' + '.org/wikipedia/commons/thumb/';

  final List<Map<String, dynamic>> itens = [
    // ==================== FILMES COMPLETOS ====================
    {
      'titulo': 'Big Buck Bunny (Animacao HD)',
      'categoria': 'Filmes',
      'local': 'Familia / Infantil',
      'idioma': 'Dublado',
      'capa_url': '${w}c/c5/Big_buck_bunny_poster_big.jpg/440px-Big_buck_bunny_poster_big.jpg',
      'stream_url': '${g}BigBuckBunny.mp4',
    },
    {
      'titulo': 'Tears of Steel (Ficcao Cientifica)',
      'categoria': 'Filmes',
      'local': 'Acao / Sci-Fi',
      'idioma': 'Legendado',
      'capa_url': '${w}2/23/Tears_of_Steel_poster.jpg/440px-Tears_of_Steel_poster.jpg',
      'stream_url': '${g}TearsOfSteel.mp4',
    },
    {
      'titulo': 'Sintel - A Busca pelo Dragao',
      'categoria': 'Filmes',
      'local': 'Aventura / Fantasia',
      'idioma': 'Legendado',
      'capa_url': '${w}8/8f/Sintel_poster.jpg/440px-Sintel_poster.jpg',
      'stream_url': '${g}Sintel.mp4',
    },
    {
      'titulo': 'A Noite dos Mortos-Vivos (1968)',
      'categoria': 'Filmes',
      'local': 'Classico Terror',
      'idioma': 'Legendado',
      'capa_url': '${w}5/53/Night_of_the_Living_Dead_%281968%29_theatrical_poster.jpg/440px-Night_of_the_Living_Dead_%281968%29_theatrical_poster.jpg',
      'stream_url': 'https://archive' + '.org/download/night_of_the_living_dead/night_of_the_living_dead_512kb.mp4',
    },
    {
      'titulo': 'Elephants Dream (Animacao)',
      'categoria': 'Filmes',
      'local': 'Ficcao / Arte',
      'idioma': 'Legendado',
      'capa_url': '${w}e/e8/Elephants_Dream_s5_proog.jpg/440px-Elephants_Dream_s5_proog.jpg',
      'stream_url': '${g}ElephantsDream.mp4',
    },

    // ==================== SÉRIES LIVRES ====================
    {
      'titulo': 'Cosmos Laundromat - Temp 1 Ep 1',
      'categoria': 'Series',
      'local': 'Serie Sci-Fi',
      'idioma': 'Legendado',
      'capa_url': '${w}6/6f/Cosmos_Laundromat_-_First_Cycle_-_Official_Poster.jpg/440px-Cosmos_Laundromat_-_First_Cycle_-_Official_Poster.jpg',
      'stream_url': '${g}ForBiggerBlazes.mp4',
    },
    {
      'titulo': 'Charge - Serie Acao Ep 1',
      'categoria': 'Series',
      'local': 'Serie Acao',
      'idioma': 'Dublado',
      'capa_url': '${w}2/23/Tears_of_Steel_poster.jpg/440px-Tears_of_Steel_poster.jpg',
      'stream_url': '${g}ForBiggerEscapes.mp4',
    },

    // ==================== TV ABERTA & MUNDO ====================
    {
      'titulo': 'Record News Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Brasil Goias Nacional',
      'idioma': 'Dublado',
      'capa_url': 'https://upload.wikimedia' + '.org/wikipedia/pt/thumb/7/75/Logotipo_da_Record_News.png/440px-Logotipo_da_Record_News.png',
      'stream_url': 'https://ads.ottera' + '.tv/playlist.m3u8?network_id=2116',
    },
    {
      'titulo': 'Canal Gov Brasil Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Brasilia Goias Nacional',
      'idioma': 'Dublado',
      'capa_url': '${w}1/11/Canal_Gov_logo.png/440px-Canal_Gov_logo.png',
      'stream_url': 'https://canalgov-stream.ebc' + '.com.br/index.m3u8',
    },
    {
      'titulo': 'NASA TV International HD',
      'categoria': 'TV Mundo',
      'local': 'EUA Espaco Ao Vivo',
      'idioma': 'Legendado',
      'capa_url': '${w}e/e5/NASA_logo.svg/440px-NASA_logo.svg.png',
      'stream_url': 'https://ntv1.akamaized' + '.net/hls/live/2014075/NASA-NTV1-HLS/master.m3u8',
    },
  ];

  final batch = FirebaseFirestore.instance.batch();
  for (var item in itens) {
    batch.set(col.doc(), item);
  }
  await batch.commit();

  // ==================== RÁDIOS & MÚSICAS 24H (TODOS OS RITMOS) ====================
  final ritmos = [
    {'tag': 'gospel', 'rotulo': 'Gospel / Evangelico 24h'},
    {'tag': 'sertanejo', 'rotulo': 'Sertanejo / Modao 24h'},
    {'tag': 'hiphop', 'rotulo': 'Hip-Hop / Rap 24h'},
    {'tag': 'pagode', 'rotulo': 'Pagode / Samba 24h'},
    {'tag': 'goiania', 'rotulo': 'Goiania Goias Ao Vivo'},
  ];

  for (var r in ritmos) {
    try {
      final tagAtual = r['tag']!;
      final uriRadio = Uri.https('de1.api.radio-browser' + '.info', '/json/stations/byname/$tagAtual', {'limit': '12', 'hidebroken': 'true'});
      final res = await http.get(uriRadio);
      if (res.statusCode == 200) {
        final List estacoes = jsonDecode(res.body);
        final batchRadio = FirebaseFirestore.instance.batch();
        for (var st in estacoes) {
          final stream = (st['url_resolved'] ?? '').toString();
          if (stream.startsWith('http')) {
            batchRadio.set(col.doc(), {
              'titulo': (st['name'] ?? 'Radio 24h').toString().trim(),
              'categoria': 'Musicas 24h',
              'local': r['rotulo'],
              'idioma': 'Dublado',
              'capa_url': (st['favicon'] ?? '').toString(),
              'stream_url': stream,
            });
          }
        }
        await batchRadio.commit();
      }
    } catch (_) {}
  }

  // ==================== TVS ABERTAS DO BRASIL ====================
  try {
    final uriIptv = Uri.https('iptv-org.github' + '.io', '/iptv/countries/br.m3u');
    final res = await http.get(uriIptv);
    if (res.statusCode == 200) {
      final linhas = res.body.split('\n');
      final batchBR = FirebaseFirestore.instance.batch();
      int count = 0;
      for (int i = 0; i < linhas.length - 1; i++) {
        if (linhas[i].startsWith('#EXTINF')) {
          final info = linhas[i];
          final link = linhas[i + 1].trim();
          if (link.startsWith('http')) {
            final nome = info.contains(',') ? info.split(',').last.trim() : 'TV Aberta BR';
            String logo = '';
            if (info.contains('tvg-logo="')) {
              final partes = info.split('tvg-logo="');
              if (partes.length > 1) logo = partes[1].split('"')[0];
            }
            batchBR.set(col.doc(), {
              'titulo': nome,
              'categoria': 'TV Aberta',
              'local': 'Brasil Estados Locais',
              'idioma': 'Dublado',
              'capa_url': logo,
              'stream_url': link,
            });
            count++;
            if (count >= 60) break;
          }
        }
      }
      await batchBR.commit();
    }
  } catch (_) {}
}

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

Future<void> carregarCatalogoCompletoInicial() async {
  final col = FirebaseFirestore.instance.collection('catalogo_v4');
  final check = await col.limit(3).get();
  if (check.docs.length >= 3) return;

  const String gBase = 'https://googleapis.com';
  const String wBase = 'https://wikimedia.org';

  final List<Map<String, dynamic>> itens = [
    // ==================== FILMES COMPLETOS ====================
    {
      'titulo': 'Big Buck Bunny (Animacao HD)',
      'categoria': 'Filmes',
      'local': 'Familia / Infantil',
      'idioma': 'Dublado',
      'capa_url': '${wBase}c/c5/Big_buck_bunny_poster_big.jpg/440px-Big_buck_bunny_poster_big.jpg',
      'stream_url': '${gBase}BigBuckBunny.mp4',
    },
    {
      'titulo': 'Tears of Steel (Ficcao Cientifica)',
      'categoria': 'Filmes',
      'local': 'Acao / Sci-Fi',
      'idioma': 'Legendado',
      'capa_url': '${wBase}2/23/Tears_of_Steel_poster.jpg/440px-Tears_of_Steel_poster.jpg',
      'stream_url': '${gBase}TearsOfSteel.mp4',
    },
    {
      'titulo': 'Sintel - A Busca pelo Dragao',
      'categoria': 'Filmes',
      'local': 'Aventura / Fantasia',
      'idioma': 'Legendado',
      'capa_url': '${wBase}8/8f/Sintel_poster.jpg/440px-Sintel_poster.jpg',
      'stream_url': '${gBase}Sintel.mp4',
    },
    {
      'titulo': 'A Noite dos Mortos-Vivos (1968)',
      'categoria': 'Filmes',
      'local': 'Classico Terror',
      'idioma': 'Legendado',
      'capa_url': '${wBase}5/53/Night_of_the_Living_Dead_%281968%29_theatrical_poster.jpg/440px-Night_of_the_Living_Dead_%281968%29_theatrical_poster.jpg',
      'stream_url': 'https://archive.org',
    },
    {
      'titulo': 'Elephants Dream (Animacao)',
      'categoria': 'Filmes',
      'local': 'Ficcao / Arte',
      'idioma': 'Legendado',
      'capa_url': '${wBase}e/e8/Elephants_Dream_s5_proog.jpg/440px-Elephants_Dream_s5_proog.jpg',
      'stream_url': '${gBase}ElephantsDream.mp4',
    },

    // ==================== SÉRIES LIVRES ====================
    {
      'titulo': 'Cosmos Laundromat - Temp 1 Ep 1',
      'categoria': 'Series',
      'local': 'Serie Sci-Fi',
      'idioma': 'Legendado',
      'capa_url': '${wBase}6/6f/Cosmos_Laundromat_-_First_Cycle_-_Official_Poster.jpg/440px-Cosmos_Laundromat_-_First_Cycle_-_Official_Poster.jpg',
      'stream_url': '${gBase}ForBiggerBlazes.mp4',
    },
    {
      'titulo': 'Charge - Serie Acao Ep 1',
      'categoria': 'Series',
      'local': 'Serie Acao',
      'idioma': 'Dublado',
      'capa_url': '${wBase}2/23/Tears_of_Steel_poster.jpg/440px-Tears_of_Steel_poster.jpg',
      'stream_url': '${gBase}ForBiggerEscapes.mp4',
    },

    // ==================== TV ABERTA & MUNDO ====================
    {
      'titulo': 'Record News Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Brasil Goias Nacional',
      'idioma': 'Dublado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://ottera.tv',
    },
    {
      'titulo': 'Canal Gov Brasil Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Brasilia Goias Nacional',
      'idioma': 'Dublado',
      'capa_url': '${wBase}1/11/Canal_Gov_logo.png/440px-Canal_Gov_logo.png',
      'stream_url': 'https://ebc.com.br',
    },
    {
      'titulo': 'NASA TV International HD',
      'categoria': 'TV Mundo',
      'local': 'EUA Espaco Ao Vivo',
      'idioma': 'Legendado',
      'capa_url': '${wBase}e/e5/NASA_logo.svg/440px-NASA_logo.svg.png',
      'stream_url': 'https://akamaized.net',
    },
  ];

  final batch = FirebaseFirestore.instance.batch();
  for (var item in itens) {
    batch.set(col.doc(), item);
  }
  await batch.commit();

  // Puxa Rádios 24h (Gospel, Sertanejo, Hip-Hop, Pagode e Goiânia)
  final ritmos = [
    {'tag': 'gospel', 'rotulo': 'Gospel / Evangelico 24h'},
    {'tag': 'sertanejo', 'rotulo': 'Sertanejo / Modao 24h'},
    {'tag': 'hiphop', 'rotulo': 'Hip-Hop / Rap 24h'},
    {'tag': 'pagode', 'rotulo': 'Pagode / Samba 24h'},
    {'tag': 'goiania', 'rotulo': 'Goiania Goias Ao Vivo'},
  ];

  for (var r in ritmos) {
    try {
      final url = 'https://radio-browser.info{r['tag']}?limit=10&hidebroken=true';
      final res = await http.get(Uri.parse(url));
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

  // Puxa TVs Abertas do Brasil
  try {
    final res = await http.get(Uri.parse('https://github.io'));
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

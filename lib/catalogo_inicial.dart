import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

Future<void> carregarCatalogoCompletoInicial() async {
  final col = FirebaseFirestore.instance.collection('catalogo_v3');
  final check = await col.limit(3).get();
  if (check.docs.length >= 3) return;

  final List<Map<String, dynamic>> itens = [
    // ==================== FILMES COMPLETOS ====================
    {
      'titulo': 'Big Buck Bunny (Animacao HD)',
      'categoria': 'Filmes',
      'local': 'Familia / Infantil',
      'idioma': 'Dublado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
    },
    {
      'titulo': 'Tears of Steel (Ficcao Cientifica)',
      'categoria': 'Filmes',
      'local': 'Acao / Sci-Fi',
      'idioma': 'Legendado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
    },
    {
      'titulo': 'Sintel - A Busca pelo Dragao',
      'categoria': 'Filmes',
      'local': 'Aventura / Fantasia',
      'idioma': 'Legendado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
    },
    {
      'titulo': 'A Noite dos Mortos-Vivos (1968)',
      'categoria': 'Filmes',
      'local': 'Classico Terror',
      'idioma': 'Legendado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://archive.org',
    },

    // ==================== SÉRIES LIVRES ====================
    {
      'titulo': 'Cosmos Laundromat - Temp 1 Ep 1',
      'categoria': 'Series',
      'local': 'Serie Sci-Fi',
      'idioma': 'Legendado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
    },
    {
      'titulo': 'Charge - Serie Acao Ep 1',
      'categoria': 'Series',
      'local': 'Serie Acao',
      'idioma': 'Dublado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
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
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://ebc.com.br',
    },
    {
      'titulo': 'NASA TV International HD',
      'categoria': 'TV Mundo',
      'local': 'EUA Espaco Ao Vivo',
      'idioma': 'Legendado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://akamaized.net',
    },
  ];

  final batch = FirebaseFirestore.instance.batch();
  for (var item in itens) {
    batch.set(col.doc(), item);
  }
  await batch.commit();

  // Puxa automaticamente Rádios 24h (Gospel, Sertanejo, Hip-Hop, Pop e Locais de Goiás)
  final ritmos = [
    {'tag': 'gospel', 'rotulo': 'Gospel / Evangelico 24h'},
    {'tag': 'sertanejo', 'rotulo': 'Sertanejo / Modao 24h'},
    {'tag': 'hiphop', 'rotulo': 'Hip-Hop / Rap 24h'},
    {'tag': 'pagode', 'rotulo': 'Pagode / Samba 24h'},
    {'tag': 'goiania', 'rotulo': 'Goiania Goias Ao Vivo'},
  ];

  for (var r in ritmos) {
    try {
      final url = 'https://radio-browser.info{r['tag']}?limit=12&hidebroken=true';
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

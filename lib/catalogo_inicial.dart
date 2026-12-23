import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

Future<void> carregarCatalogoCompletoInicial() async {
  final col = FirebaseFirestore.instance.collection('catalogo');
  final check = await col.limit(5).get();
  if (check.docs.length >= 5) return;

  final List<Map<String, dynamic>> itens = [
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
    {
      'titulo': 'Elephants Dream (Animacao)',
      'categoria': 'Filmes',
      'local': 'Ficcao / Arte',
      'idioma': 'Legendado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
    },
    {
      'titulo': 'Cosmos Laundromat - Temp 1 Ep 1',
      'categoria': 'Series',
      'local': 'Serie Sci-Fi',
      'idioma': 'Legendado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
    },
    {
      'titulo': 'Charge - Serie Acao Futurista Ep 1',
      'categoria': 'Series',
      'local': 'Serie Acao',
      'idioma': 'Dublado',
      'capa_url': 'https://wikimedia.org',
      'stream_url': 'https://googleapis.com',
    },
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
              if (partes.length > 1) {
                logo = partes[1].split('"')[0];
              }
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
            if (count >= 80) break;
          }
        }
      }
      await batchBR.commit();
    }
  } catch (_) {}
}

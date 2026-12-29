import 'dart:convert';
import 'package:http/http.dart' as http;

Future<List<Map<String, dynamic>>> buscarAcervoCompletoOnline() async {
  final List<Map<String, dynamic>> listaFinal = [];

  for (var termo in ['korean', 'drama', 'love']) {
    try {
      final resKr = await http.get(Uri.https('api.tvmaze' + '.com', '/search/shows', {'q': termo}));
      if (resKr.statusCode == 200) {
        for (var item in jsonDecode(resKr.body)) {
          final show = item['show'];
          final nome = (show['name'] ?? 'Dorama').toString();
          final img = show['image'] != null ? (show['image']['medium'] ?? '') : '';
          final lang = (show['language'] ?? '').toString();
          if (img.toString().isNotEmpty && (termo == 'korean' || lang == 'Korean' || lang == 'Japanese')) {
            listaFinal.add({
              'titulo': nome,
              'categoria': 'Series',
              'genero': 'Series Coreanas',
              'local': 'Dorama Asiatico • HD',
              'idioma': 'Legendado',
              'sinopse': (show['summary'] ?? 'Dorama disponivel no SineGo.').toString().replaceAll(RegExp(r'<[^>]*>'), ''),
              'capa_url': img,
              'stream_url': 'PORTAL:https://www.viki' + '.com',
            });
          }
        }
      }
    } catch (_) {}
  }

  for (int pg = 0; pg <= 1; pg++) {
    try {
      final resShows = await http.get(Uri.https('api.tvmaze' + '.com', '/shows', {'page': '$pg'}));
      if (resShows.statusCode == 200) {
        final List shows = jsonDecode(resShows.body);
        for (int i = 0; i < shows.length && i < 80; i++) {
          final show = shows[i];
          final nome = (show['name'] ?? 'SineGo').toString();
          final img = show['image'] != null ? (show['image']['medium'] ?? '') : '';
          final gens = (show['genres'] as List?)?.join(', ') ?? '';
          if (img.toString().isEmpty) continue;
          String gen = 'Acao & Crimes';
          if (gens.contains('Romance') || gens.contains('Drama')) gen = 'Romance & Drama';
          else if (gens.contains('Science-Fiction') || gens.contains('Fantasy') || gens.contains('Anime')) gen = 'Ficcao & Fantasia';
          else if (gens.contains('Horror') || gens.contains('Thriller') || gens.contains('Mystery')) gen = 'Terror & Suspense';
          else if (gens.contains('Comedy') || gens.contains('Family')) gen = 'Comedia';

          final q = Uri.encodeComponent(nome);
          final portalUrl = (i % 3 == 0)
              ? ('PORTAL:https://www.netmovies' + '.com.br/search?q=$q')
              : ((i % 3 == 1) ? ('PORTAL:https://www.runtime' + '.tv') : ('PORTAL:https://pluto' + '.tv/br/on-demand'));

          listaFinal.add({
            'titulo': nome,
            'categoria': i % 2 == 0 ? 'Series' : 'Filmes',
            'genero': gen,
            'local': '$gens • HD',
            'idioma': i % 3 == 0 ? 'Legendado' : 'Dublado',
            'sinopse': (show['summary'] ?? 'Titulo em alta no SineGo.').toString().replaceAll(RegExp(r'<[^>]*>'), ''),
            'capa_url': img,
            'stream_url': portalUrl,
          });
        }
      }
    } catch (_) {}
  }

  try {
    final res = await http.get(Uri.https('iptv-org.github' + '.io', '/iptv/countries/br.m3u'));
    if (res.statusCode == 200) {
      final linhas = res.body.split('\n');
      int c = 0;
      for (int i = 0; i < linhas.length - 1; i++) {
        if (linhas[i].startsWith('#EXTINF')) {
          final info = linhas[i];
          final link = linhas[i + 1].trim();
          if (link.startsWith('http')) {
            final nome = info.contains(',') ? info.split(',').last.trim() : 'TV Aberta';
            final logo = info.contains('tvg-logo="') ? info.split('tvg-logo="')[1].split('"')[0] : '';
            listaFinal.add({'titulo': nome, 'categoria': 'TV Aberta', 'genero': 'TV Aberta', 'local': 'Brasil Estados Locais', 'idioma': 'Dublado', 'sinopse': 'Ao vivo.', 'capa_url': logo, 'stream_url': link});
            if (++c >= 60) break;
          }
        }
      }
    }
  } catch (_) {}

  return listaFinal;
}

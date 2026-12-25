List<Map<String, dynamic>> obterItensInstantaneos() {
  final g = 'https://commondatastorage.googleapis' + '.com/gtv-videos-bucket/sample/';
  final w = 'https://upload.wikimedia' + '.org/wikipedia/commons/thumb/';
  final yt = 'https://www.youtube' + '.com/watch?v=';
  final ytImg = 'https://img.youtube' + '.com/vi/';

  return [
    // ==================== TV LOCAL GOIÂNIA / GOIÁS & ABERTA BRASIL ====================
    {
      'titulo': 'Record News / Record Goias',
      'categoria': 'TV Aberta',
      'local': 'Goiania Goias Brasil',
      'idioma': 'Dublado',
      'capa_url': 'https://upload.wikimedia' + '.org/wikipedia/pt/thumb/7/75/Logotipo_da_Record_News.png/440px-Logotipo_da_Record_News.png',
      'stream_url': 'https://ads.ottera' + '.tv/playlist.m3u8?network_id=2116',
    },
    {
      'titulo': 'TV Brasil Central (TBC Goiania)',
      'categoria': 'TV Aberta',
      'local': 'Goiania Goias Ao Vivo',
      'idioma': 'Dublado',
      'capa_url': '${w}1/11/Canal_Gov_logo.png/440px-Canal_Gov_logo.png',
      'stream_url': 'https://canalgov-stream.ebc' + '.com.br/index.m3u8',
    },
    {
      'titulo': 'TV Alego Goias Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Goiania Goias Legislativa',
      'idioma': 'Dublado',
      'capa_url': '${w}1/11/Canal_Gov_logo.png/440px-Canal_Gov_logo.png',
      'stream_url': '${yt}jfKfPfyJRdk',
    },
    {
      'titulo': 'SBT News Ao Vivo Brasil',
      'categoria': 'TV Aberta',
      'local': 'Goiania Sao Paulo Nacional',
      'idioma': 'Dublado',
      'capa_url': '${w}4/41/SBT_logo_2014.svg/440px-SBT_logo_2014.svg.png',
      'stream_url': '${yt}4xDzrJKXOOY',
    },
    {
      'titulo': 'Band Jornalismo Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Goiania Brasil Nacional',
      'idioma': 'Dublado',
      'capa_url': '${w}2/26/Rede_Bandeirantes_logo_2011.svg/440px-Rede_Bandeirantes_logo_2011.svg.png',
      'stream_url': '${yt}rUxyKA_-grg',
    },

    // ==================== FILMES COMPLETOS (DUBLADOS & LEGENDADOS) ====================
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
    {
      'titulo': 'Spring - Serie Fantasia Ep 1',
      'categoria': 'Series',
      'local': 'Serie Aventura',
      'idioma': 'Dublado',
      'capa_url': '${w}8/8f/Sintel_poster.jpg/440px-Sintel_poster.jpg',
      'stream_url': '${g}ForBiggerFun.mp4',
    },

    // ==================== MÚSICAS & RÁDIOS 24H (TODOS OS RITMOS) ====================
    {
      'titulo': 'Radio Gospel Adoracao 24h',
      'categoria': 'Musicas 24h',
      'local': 'Evangelico / Gospel Goias',
      'idioma': 'Dublado',
      'capa_url': '',
      'stream_url': 'https://stream.zeno' + '.fm/0r0xa792kwzuv',
    },
    {
      'titulo': 'Radio Sertanejo Modao 24h',
      'categoria': 'Musicas 24h',
      'local': 'Sertanejo / Goiania Goias',
      'idioma': 'Dublado',
      'capa_url': '',
      'stream_url': 'https://stream.zeno' + '.fm/f3wvbbqmdg8uv',
    },
    {
      'titulo': 'Radio Hip-Hop & Rap 24h',
      'categoria': 'Musicas 24h',
      'local': 'Hip-Hop / Black Music',
      'idioma': 'Legendado',
      'capa_url': '',
      'stream_url': 'https://stream.zeno' + '.fm/yn65fsaurfhvv',
    },
    {
      'titulo': 'Radio Pagode & Samba 24h',
      'categoria': 'Musicas 24h',
      'local': 'Pagode / Brasil',
      'idioma': 'Dublado',
      'capa_url': '',
      'stream_url': 'https://stream.zeno' + '.fm/8v6s0w68f0hvv',
    },
  ];
}

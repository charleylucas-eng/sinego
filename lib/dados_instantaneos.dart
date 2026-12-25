List<Map<String, dynamic>> obterItensInstantaneos() {
  final g = 'https://commondatastorage.googleapis' + '.com/gtv-videos-bucket/sample/';
  final yt = 'https://www.youtube' + '.com/watch?v=';
  final img = 'https://img.youtube' + '.com/vi/';

  return [
    // ==================== FILMES MAIS ASSISTIDOS (GRATUITOS / LIVRES) ====================
    {
      'titulo': 'O Chamado da Floresta (Aventura Dublado)',
      'categoria': 'Filmes',
      'local': 'Top 1 Brasil • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}M7lc1UVf-VE/hqdefault.jpg',
      'stream_url': '${yt}M7lc1UVf-VE',
    },
    {
      'titulo': 'Tears of Steel (Acao & Ficcao HD)',
      'categoria': 'Filmes',
      'local': 'Top 2 Sci-Fi • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}R6MlUcmOul8/hqdefault.jpg',
      'stream_url': '${g}TearsOfSteel.mp4',
    },
    {
      'titulo': 'Sintel - A Busca pelo Dragao (Fantasia)',
      'categoria': 'Filmes',
      'local': 'Top 3 Fantasia • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}eRsGyueVLvQ/hqdefault.jpg',
      'stream_url': '${g}Sintel.mp4',
    },
    {
      'titulo': 'Big Buck Bunny (Comedia Familia)',
      'categoria': 'Filmes',
      'local': 'Infantil • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}aqz-KE-bpKQ/hqdefault.jpg',
      'stream_url': '${g}BigBuckBunny.mp4',
    },
    {
      'titulo': 'A Noite dos Mortos-Vivos (Terror Cult)',
      'categoria': 'Filmes',
      'local': 'Terror Classico',
      'idioma': 'Legendado',
      'capa_url': '${img}H_v7c1_A8zY/hqdefault.jpg',
      'stream_url': 'https://archive' + '.org/download/night_of_the_living_dead/night_of_the_living_dead_512kb.mp4',
    },
    {
      'titulo': 'Charge - Operacao Futurista (Acao)',
      'categoria': 'Lancamentos',
      'local': 'Destaque VIP • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}UXqq0ZvbOnk/hqdefault.jpg',
      'stream_url': '${g}ForBiggerBlazes.mp4',
    },
    {
      'titulo': 'Wing It! (Comedia & Aventura HD)',
      'categoria': 'Lancamentos',
      'local': 'Lancamento VIP • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}u9vK5utTcxE/hqdefault.jpg',
      'stream_url': '${g}ForBiggerEscapes.mp4',
    },

    // ==================== SÉRIES MAIS ASSISTIDAS ====================
    {
      'titulo': 'Cosmos Laundromat - Temp 1 Ep 1',
      'categoria': 'Series',
      'local': 'Serie Sci-Fi • Premiada',
      'idioma': 'Legendado',
      'capa_url': '${img}Y-rmzh0PI3c/hqdefault.jpg',
      'stream_url': '${g}ElephantsDream.mp4',
    },
    {
      'titulo': 'Spring - Cronicas da Montanha Ep 1',
      'categoria': 'Series',
      'local': 'Serie Fantasia • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}WhWc3b3KhnY/hqdefault.jpg',
      'stream_url': '${g}ForBiggerFun.mp4',
    },
    {
      'titulo': 'Hero - Batalha Final Ep 1',
      'categoria': 'Series',
      'local': 'Serie Acao • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}pC328_5E0_w/hqdefault.jpg',
      'stream_url': '${g}ForBiggerJoyrides.mp4',
    },
    {
      'titulo': 'Agent 327 - Missao Secreta Ep 1',
      'categoria': 'Series',
      'local': 'Serie Espionagem • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}mN0zPOpADL4/hqdefault.jpg',
      'stream_url': '${g}ForBiggerMeltdowns.mp4',
    },

    // ==================== TV ABERTA LOCAL & NACIONAL ====================
    {
      'titulo': 'Record News / Goias Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Goiania Goias Brasil',
      'idioma': 'Dublado',
      'capa_url': '${img}v29_23839_A/hqdefault.jpg',
      'stream_url': 'https://ads.ottera' + '.tv/playlist.m3u8?network_id=2116',
    },
    {
      'titulo': 'Canal Gov Brasil Ao Vivo',
      'categoria': 'TV Aberta',
      'local': 'Brasilia Goias Nacional',
      'idioma': 'Dublado',
      'capa_url': '${img}jfKfPfyJRdk/hqdefault.jpg',
      'stream_url': 'https://canalgov-stream.ebc' + '.com.br/index.m3u8',
    },
    {
      'titulo': 'NASA TV International 24h',
      'categoria': 'TV Fechada',
      'local': 'Documentarios VIP • HD',
      'idioma': 'Legendado',
      'capa_url': '${img}21X5lGlDOfg/hqdefault.jpg',
      'stream_url': 'https://ntv1.akamaized' + '.net/hls/live/2014075/NASA-NTV1-HLS/master.m3u8',
    },

    // ==================== MÚSICAS & RÁDIOS 24H ====================
    {
      'titulo': 'Radio Gospel Adoracao 24h',
      'categoria': 'Musicas 24h',
      'local': 'Evangelico / Gospel',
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

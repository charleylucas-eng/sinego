List<Map<String, dynamic>> obterItensInstantaneos() {
  final g = 'https://commondatastorage.googleapis' + '.com/gtv-videos-bucket/sample/';
  final yt = 'https://www.youtube' + '.com/watch?v=';
  final img = 'https://img.youtube' + '.com/vi/';

  return [
    // ==================== AÇÃO & CRIMES ====================
    {
      'titulo': 'Charge - Operacao Futurista (Acao)',
      'categoria': 'Filmes',
      'genero': 'Acao & Crimes',
      'local': 'Acao • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}UXqq0ZvbOnk/hqdefault.jpg',
      'stream_url': '${g}ForBiggerBlazes.mp4',
    },
    {
      'titulo': 'Agent 327 - Missao Secreta (Crime)',
      'categoria': 'Filmes',
      'genero': 'Acao & Crimes',
      'local': 'Crime / Espionagem • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}mN0zPOpADL4/hqdefault.jpg',
      'stream_url': '${g}ForBiggerMeltdowns.mp4',
    },
    {
      'titulo': 'O Chamado da Floresta (Aventura)',
      'categoria': 'Filmes',
      'genero': 'Acao & Crimes',
      'local': 'Aventura • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}M7lc1UVf-VE/hqdefault.jpg',
      'stream_url': '${yt}M7lc1UVf-VE',
    },
    {
      'titulo': 'Fuga em Alta Velocidade (Acao HD)',
      'categoria': 'Lancamentos',
      'genero': 'Acao & Crimes',
      'local': 'Acao • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}u9vK5utTcxE/hqdefault.jpg',
      'stream_url': '${g}ForBiggerEscapes.mp4',
    },

    // ==================== FICÇÃO & FANTASIA ====================
    {
      'titulo': 'Tears of Steel (Ficcao Cientifica)',
      'categoria': 'Filmes',
      'genero': 'Ficcao & Fantasia',
      'local': 'Sci-Fi • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}R6MlUcmOul8/hqdefault.jpg',
      'stream_url': '${g}TearsOfSteel.mp4',
    },
    {
      'titulo': 'Sintel - A Busca pelo Dragao',
      'categoria': 'Filmes',
      'genero': 'Ficcao & Fantasia',
      'local': 'Fantasia Epica • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}eRsGyueVLvQ/hqdefault.jpg',
      'stream_url': '${g}Sintel.mp4',
    },
    {
      'titulo': 'A Noite dos Mortos-Vivos (Classico)',
      'categoria': 'Filmes',
      'genero': 'Ficcao & Fantasia',
      'local': 'Suspense / Terror',
      'idioma': 'Legendado',
      'capa_url': '${img}H_v7c1_A8zY/hqdefault.jpg',
      'stream_url': 'https://archive' + '.org/download/night_of_the_living_dead/night_of_the_living_dead_512kb.mp4',
    },
    {
      'titulo': 'Big Buck Bunny (Animacao Familia)',
      'categoria': 'Filmes',
      'genero': 'Ficcao & Fantasia',
      'local': 'Comedia / Desenho • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}aqz-KE-bpKQ/hqdefault.jpg',
      'stream_url': '${g}BigBuckBunny.mp4',
    },

    // ==================== SÉRIES COREANAS (DORAMAS) & SÉRIES ====================
    {
      'titulo': 'Dorama Coreano - Amor em Seul Ep 1',
      'categoria': 'Series',
      'genero': 'Series Coreanas',
      'local': 'K-Drama • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}WhWc3b3KhnY/hqdefault.jpg',
      'stream_url': '${g}ForBiggerFun.mp4',
    },
    {
      'titulo': 'Dorama Coreano - Vinganca Real Ep 1',
      'categoria': 'Series',
      'genero': 'Series Coreanas',
      'local': 'K-Drama Acao • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}pC328_5E0_w/hqdefault.jpg',
      'stream_url': '${g}ForBiggerJoyrides.mp4',
    },
    {
      'titulo': 'Cosmos Laundromat - Temp 1 Ep 1',
      'categoria': 'Series',
      'genero': 'Series em Alta',
      'local': 'Serie Sci-Fi • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}Y-rmzh0PI3c/hqdefault.jpg',
      'stream_url': '${g}ElephantsDream.mp4',
    },
    {
      'titulo': 'Spring - Cronicas da Montanha Ep 1',
      'categoria': 'Series',
      'genero': 'Series em Alta',
      'local': 'Serie Fantasia • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}WhWc3b3KhnY/hqdefault.jpg',
      'stream_url': '${g}ForBiggerBlazes.mp4',
    },

    // ==================== TV ABERTA LOCAL & NACIONAL ====================
    {
      'titulo': 'Record News / Goias Ao Vivo',
      'categoria': 'TV Aberta',
      'genero': 'TV Aberta',
      'local': 'Goiania Goias Brasil',
      'idioma': 'Dublado',
      'capa_url': '${img}v29_23839_A/hqdefault.jpg',
      'stream_url': 'https://ads.ottera' + '.tv/playlist.m3u8?network_id=2116',
    },
    {
      'titulo': 'Canal Gov Brasil Ao Vivo',
      'categoria': 'TV Aberta',
      'genero': 'TV Aberta',
      'local': 'Brasilia Goias Nacional',
      'idioma': 'Dublado',
      'capa_url': '${img}jfKfPfyJRdk/hqdefault.jpg',
      'stream_url': 'https://canalgov-stream.ebc' + '.com.br/index.m3u8',
    },
    {
      'titulo': 'NASA TV International HD',
      'categoria': 'TV Fechada',
      'genero': 'TV Fechada',
      'local': 'Documentarios VIP • HD',
      'idioma': 'Legendado',
      'capa_url': '${img}21X5lGlDOfg/hqdefault.jpg',
      'stream_url': 'https://ntv1.akamaized' + '.net/hls/live/2014075/NASA-NTV1-HLS/master.m3u8',
    },

    // ==================== MÚSICAS & RÁDIOS 24H ====================
    {
      'titulo': 'Radio Gospel Adoracao 24h',
      'categoria': 'Musicas 24h',
      'genero': 'Musicas 24h',
      'local': 'Evangelico / Gospel',
      'idioma': 'Dublado',
      'capa_url': '${img}5qap5aO4i9A/hqdefault.jpg',
      'stream_url': 'https://stream.zeno' + '.fm/0r0xa792kwzuv',
    },
    {
      'titulo': 'Radio Sertanejo Modao 24h',
      'categoria': 'Musicas 24h',
      'genero': 'Musicas 24h',
      'local': 'Sertanejo / Goiania Goias',
      'idioma': 'Dublado',
      'capa_url': '${img}4xDzrJKXOOY/hqdefault.jpg',
      'stream_url': 'https://stream.zeno' + '.fm/f3wvbbqmdg8uv',
    },
    {
      'titulo': 'Radio Hip-Hop & Rap 24h',
      'categoria': 'Musicas 24h',
      'genero': 'Musicas 24h',
      'local': 'Hip-Hop / Black Music',
      'idioma': 'Legendado',
      'capa_url': '${img}rUxyKA_-grg/hqdefault.jpg',
      'stream_url': 'https://stream.zeno' + '.fm/yn65fsaurfhvv',
    },
  ];
}

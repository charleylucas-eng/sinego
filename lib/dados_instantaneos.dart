List<Map<String, dynamic>> obterItensInstantaneos() {
  final g = 'https://commondatastorage.googleapis' + '.com/gtv-videos-bucket/sample/';
  final yt = 'https://www.youtube' + '.com/watch?v=';
  final img = 'https://img.youtube' + '.com/vi/';

  return [
    // ==================== FILMES MAIS ASSISTIDOS (INCLUINDO OS QUE VOCÊ ENVIOU) ====================
    {
      'titulo': 'Power Rangers - O Filme Completo Dublado',
      'categoria': 'Filmes',
      'genero': 'Acao & Crimes',
      'local': 'Top 1 Acao & Sci-Fi • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}-KhV4UBkD5w/hqdefault.jpg',
      'stream_url': '${yt}-KhV4UBkD5w',
    },
    {
      'titulo': 'Rota de Fuga (Stallone & Schwarzenegger)',
      'categoria': 'Filmes',
      'genero': 'Acao & Crimes',
      'local': 'Top 2 Acao & Suspense • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}o14IS4WP6EA/hqdefault.jpg',
      'stream_url': '${yt}o14IS4WP6EA',
    },
    {
      'titulo': 'Charge - Operacao Futurista (Acao HD)',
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
      'local': 'Espionagem • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}mN0zPOpADL4/hqdefault.jpg',
      'stream_url': '${g}ForBiggerMeltdowns.mp4',
    },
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
      'local': 'Fantasia • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}eRsGyueVLvQ/hqdefault.jpg',
      'stream_url': '${g}Sintel.mp4',
    },
    {
      'titulo': 'Big Buck Bunny (Comedia Familia)',
      'categoria': 'Filmes',
      'genero': 'Ficcao & Fantasia',
      'local': 'Animacao • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}aqz-KE-bpKQ/hqdefault.jpg',
      'stream_url': '${g}BigBuckBunny.mp4',
    },

    // ==================== SÉRIES COREANAS & SÉRIES ====================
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
      'local': 'K-Drama • Dublado',
      'idioma': 'Dublado',
      'capa_url': '${img}pC328_5E0_w/hqdefault.jpg',
      'stream_url': '${g}ForBiggerJoyrides.mp4',
    },
    {
      'titulo': 'Cosmos Laundromat - Temp 1 Ep 1',
      'categoria': 'Series',
      'genero': 'Series em Alta',
      'local': 'Sci-Fi • Legendado',
      'idioma': 'Legendado',
      'capa_url': '${img}Y-rmzh0PI3c/hqdefault.jpg',
      'stream_url': '${g}ElephantsDream.mp4',
    },

    // ==================== TV ABERTA & RÁDIOS 24H ====================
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
  ];
}

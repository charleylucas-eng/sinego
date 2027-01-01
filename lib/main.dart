import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SineGoApp());
}

class SineGoApp extends StatelessWidget {
  const SineGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SineGo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090A0F),
        primaryColor: const Color(0xFFE50914),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int abaAtual = 0;
  String textoBusca = '';
  Map<String, String>? canalTocando;
  WebViewController? webController;
  bool carregandoVideo = false;

  final List<String> abas = ['Início', 'Esportes', 'TV Aberta', 'Filmes', 'Séries'];

  final List<Map<String, String>> catalogo = [
    {
      'titulo': 'SportyNet Brasil — Futebol ao Vivo',
      'categoria': 'Esportes',
      'badge': 'AO VIVO • 24H',
      'nota': '9.9',
      'descricao': 'Futebol ao vivo 24h: Séries B e C, Bundesliga, Serie A Italiana e Copa do Nordeste.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'Pluto TV Esportes & Lutas',
      'categoria': 'Esportes',
      'badge': 'AO VIVO • HD',
      'nota': '9.8',
      'descricao': 'Transmissões esportivas 24h: futebol internacional, MMA, automobilismo e campeonatos.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'FIFA+ Futebol Mundial',
      'categoria': 'Esportes',
      'badge': 'OFICIAL FIFA',
      'nota': '9.7',
      'descricao': 'Torneios oficiais da FIFA, futebol feminino, futsal e partidas históricas 24h.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'CazéTV ao Vivo',
      'categoria': 'Esportes',
      'badge': 'AO VIVO • GRÁTIS',
      'nota': '10.0',
      'descricao': 'Brasileirão, Copa do Brasil, ligas europeias e grandes eventos esportivos ao vivo.',
      'url': 'https://youtube.com',
    },
    {
      'titulo': 'Red Bull TV Esportes',
      'categoria': 'Esportes',
      'badge': 'AO VIVO • HD',
      'nota': '9.5',
      'descricao': 'Automobilismo, surfe mundial, skate, bike e esportes radicais ao vivo.',
      'url': 'https://redbull.com',
    },
    {
      'titulo': 'Canal GOAT Esportes',
      'categoria': 'Esportes',
      'badge': 'JOGOS AO VIVO',
      'nota': '9.6',
      'descricao': 'Campeonatos estaduais, Série B e futebol internacional ao vivo.',
      'url': 'https://youtube.com',
    },
    {
      'titulo': 'SBT ao Vivo',
      'categoria': 'TV Aberta',
      'badge': 'TV ABERTA',
      'nota': '9.2',
      'descricao': 'Programação nacional ao vivo, jornalismo, novelas e entretenimento.',
      'url': 'https://sbt.com.br',
    },
    {
      'titulo': 'Pluto TV Cine Sucessos',
      'categoria': 'Filmes',
      'badge': 'DUBLADO • HD',
      'nota': '9.4',
      'descricao': 'Grandes sucessos do cinema 24 horas por dia.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'Pluto TV Séries',
      'categoria': 'Séries',
      'badge': 'MARATONA 24H',
      'nota': '9.5',
      'descricao': 'Episódios seguidos das melhores séries policiais e de drama.',
      'url': 'https://pluto.tv',
    },
  ];

  void abrirPlayer(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    final ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36',
      )
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            if (mounted) setState(() => carregandoVideo = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(item['url'] ?? 'https://pluto.tv'));

    setState(() {
      canalTocando = item;
      webController = ctrl;
      carregandoVideo = true;
    });
  }

  void fecharPlayer() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    setState(() {
      canalTocando = null;
      webController = null;
      carregandoVideo = false;
    });
  }

  void abrirPainelAdm() {
    final tituloCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String cat = 'Esportes';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141622),
        title: const Text('ADM — Novo Canal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Nome')),
            TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'URL (https://...)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
            onPressed: () {
              if (tituloCtrl.text.isEmpty || urlCtrl.text.isEmpty) return;
              setState(() {
                catalogo.insert(0, {
                  'titulo': tituloCtrl.text.trim(),
                  'categoria': cat,
                  'badge': 'NOVO • AO VIVO',
                  'nota': '9.9',
                  'descricao': 'Transmissão ao vivo.',
                  'url': urlCtrl.text.trim(),
                });
              });
              Navigator.pop(ctx);
            },
            child: const Text('Salvar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget cardPoster(Map<String, String> item) {
    return GestureDetector(
      onTap: () => abrirPlayer(item),
      child: Container(
        width: 145,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E293B), Color(0xFF0F111A)],
          ),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE50914),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(item['badge'] ?? 'HD', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                ),
                Text('★ ${item['nota'] ?? '9.5'}', style: const TextStyle(fontSize: 11, color: Color(0xFFFFB800))),
              ],
            ),
            const Spacer(),
            Center(
              child: Icon(
                item['categoria'] == 'Esportes' ? Icons.sports_soccer : Icons.live_tv,
                size: 40,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            Text(
              item['titulo'] ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget fileira(String titulo, String cat) {
    final itens = catalogo.where((e) => e['categoria'] == cat).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(titulo, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        ),
        SizedBox(
          height: 175,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: itens.length,
            itemBuilder: (ctx, i) => cardPoster(itens[i]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (canalTocando != null && webController != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: fecharPlayer),
          title: Text(canalTocando!['titulo'] ?? '', style: const TextStyle(fontSize: 15)),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: webController!),

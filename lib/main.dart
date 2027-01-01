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
        scaffoldBackgroundColor: const Color(0xFF08090E),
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
  int aba = 0;
  Map<String, String>? tocando;
  WebViewController? webCtrl;
  bool loading = false;

  final List<String> abas = ['Início', 'Esportes', 'TV Aberta', 'Filmes', 'Séries'];

  final List<Map<String, String>> itens = [
    {
      't': 'Pluto TV Esportes & Lutas',
      'c': 'Esportes',
      'b': 'AO VIVO • HD',
      'n': '9.8',
      'd': 'Futebol internacional, MMA, automobilismo e campeonatos 24h.',
      'u': 'https://pluto.tv',
    },
    {
      't': 'SportyNet Brasil',
      'c': 'Esportes',
      'b': 'FUTEBOL 24H',
      'n': '9.9',
      'd': 'Séries B e C, Bundesliga, Serie A Italiana e Copa do Nordeste.',
      'u': 'https://pluto.tv',
    },
    {
      't': 'FIFA+ Futebol Mundial',
      'c': 'Esportes',
      'b': 'OFICIAL FIFA',
      'n': '9.7',
      'd': 'Torneios oficiais da FIFA, futebol feminino e jogos clássicos.',
      'u': 'https://pluto.tv',
    },
    {
      't': 'CazéTV ao Vivo',
      'c': 'Esportes',
      'b': 'AO VIVO • GRÁTIS',
      'n': '10.0',
      'd': 'Brasileirão, Copa do Brasil, ligas europeias e eventos ao vivo.',
      'u': 'https://youtube.com',
    },
    {
      't': 'Red Bull TV Esportes',
      'c': 'Esportes',
      'b': 'AO VIVO • HD',
      'n': '9.5',
      'd': 'Automobilismo, surfe mundial, skate, bike e esportes radicais.',
      'u': 'https://redbull.com',
    },
    {
      't': 'Canal GOAT Esportes',
      'c': 'Esportes',
      'b': 'JOGOS AO VIVO',
      'n': '9.6',
      'd': 'Campeonatos estaduais, Série B e futebol internacional ao vivo.',
      'u': 'https://youtube.com',
    },
    {
      't': 'SBT ao Vivo',
      'c': 'TV Aberta',
      'b': 'TV ABERTA',
      'n': '9.2',
      'd': 'Programação nacional ao vivo, jornalismo e entretenimento.',
      'u': 'https://sbt.com.br',
    },
    {
      't': 'Pluto TV Cine Sucessos',
      'c': 'Filmes',
      'b': 'DUBLADO • HD',
      'n': '9.4',
      'd': 'Grandes sucessos do cinema 24 horas por dia.',
      'u': 'https://pluto.tv',
    },
    {
      't': 'Pluto TV Séries',
      'c': 'Séries',
      'b': 'MARATONA 24H',
      'n': '9.5',
      'd': 'Episódios seguidos das melhores séries policiais e drama.',
      'u': 'https://pluto.tv',
    },
  ];

  void play(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    final c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36',
      )
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) setState(() => loading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(item['u'] ?? 'https://pluto.tv'));

    setState(() {
      tocando = item;
      webCtrl = c;
      loading = true;
    });
  }

  void stop() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    setState(() {
      tocando = null;
      webCtrl = null;
      loading = false;
    });
  }

  void abrirAdm() {
    final tCtrl = TextEditingController();
    final uCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141622),
        title: const Text('ADM — Novo Canal Esporte'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'Nome do Canal')),
            TextField(controller: uCtrl, decoration: const InputDecoration(labelText: 'Link (https://...)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
            onPressed: () {
              if (tCtrl.text.isEmpty || uCtrl.text.isEmpty) return;
              setState(() {
                itens.insert(0, {
                  't': tCtrl.text.trim(),
                  'c': 'Esportes',
                  'b': 'AO VIVO',
                  'n': '9.9',
                  'd': 'Transmissão ao vivo.',
                  'u': uCtrl.text.trim(),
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

  Widget poster(Map<String, String> item) {
    return GestureDetector(
      onTap: () => play(item),
      child: Container(
        width: 145,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E293B), Color(0xFF0E1018)],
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
                  child: Text(item['b'] ?? 'HD', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                ),
                Text('★ ${item['n'] ?? '9.5'}', style: const TextStyle(fontSize: 11, color: Color(0xFFFFB800))),
              ],
            ),
            const Spacer(),
            Center(
              child: Icon(
                item['c'] == 'Esportes' ? Icons.sports_soccer : Icons.live_tv,
                size: 40,
                color: Colors.white70,
              ),
            ),
            const Spacer(),
            Text(
              item['t'] ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget rowCat(String titulo, String cat) {
    final list = itens.where((e) => e['c'] == cat).toList();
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
            itemCount: list.length,
            itemBuilder: (_, i) => poster(list[i]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (tocando != null && webCtrl != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: stop),
          title: Text(tocando!['t'] ?? '', style: const TextStyle(fontSize: 15)),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: webCtrl!),
            if (loading) const Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
          ],
        ),
      );
    }

    final top = itens.first;
    final catAtual = abas[aba];
    final filtrados = catAtual == 'Início'
        ? itens
        : itens.where((e) => e['c'] == catAtual).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF08090E),
        title: const Row(
          children: [
            Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 26),
            SizedBox(width: 8),
            Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: abrirAdm,
            child: const Text('+ ADM', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: aba == 0
          ? SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(

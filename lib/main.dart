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
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE50914),
          secondary: Color(0xFFFFB800),
        ),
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
  bool buscando = false;
  String textoBusca = '';
  Map<String, String>? canalTocando;
  WebViewController? webController;
  bool carregandoVideo = false;

  final List<String> abas = [
    'Início',
    'Esportes',
    'TV Aberta',
    'Filmes',
    'Séries',
  ];

  final List<Map<String, String>> catalogo = [
    {
      'titulo': 'Pluto TV Esportes & Lutas',
      'categoria': 'Esportes',
      'badge': 'AO VIVO • HD',
      'nota': '9.8',
      'cor': '0xFF14532D',
      'descricao': 'Transmissões esportivas 24h: futebol internacional, MMA, automobilismo e campeonatos.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'SportyNet Brasil',
      'categoria': 'Esportes',
      'badge': 'FUTEBOL 24H',
      'nota': '9.9',
      'cor': '0xFF1E3A8A',
      'descricao': 'Jogos ao vivo: Séries B e C, Bundesliga, Serie A Italiana e Copa do Nordeste.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'FIFA+ Futebol Mundial',
      'categoria': 'Esportes',
      'badge': 'OFICIAL FIFA',
      'nota': '9.7',
      'cor': '0xFF0F766E',
      'descricao': 'Torneios oficiais da FIFA, futebol feminino, futsal e partidas históricas 24h.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'CazéTV ao Vivo',
      'categoria': 'Esportes',
      'badge': 'AO VIVO • GRÁTIS',
      'nota': '10.0',
      'cor': '0xFF7F1D1D',
      'descricao': 'Brasileirão, Copa do Brasil, ligas europeias e grandes eventos esportivos ao vivo.',
      'url': 'https://youtube.com',
    },
    {
      'titulo': 'Red Bull TV Esportes',
      'categoria': 'Esportes',
      'badge': 'AO VIVO • HD',
      'nota': '9.5',
      'cor': '0xFF312E81',
      'descricao': 'Automobilismo, surfe mundial, skate, bike e esportes radicais ao vivo.',
      'url': 'https://redbull.com',
    },
    {
      'titulo': 'Canal GOAT Esportes',
      'categoria': 'Esportes',
      'badge': 'JOGOS AO VIVO',
      'nota': '9.6',
      'cor': '0xFF3F6212',
      'descricao': 'Campeonatos estaduais, Série B e futebol internacional ao vivo.',
      'url': 'https://youtube.com',
    },
    {
      'titulo': 'SBT ao Vivo',
      'categoria': 'TV Aberta',
      'badge': 'TV ABERTA',
      'nota': '9.2',
      'cor': '0xFF1E293B',
      'descricao': 'Programação nacional ao vivo, jornalismo, novelas e entretenimento.',
      'url': 'https://sbt.com.br',
    },
    {
      'titulo': 'Band ao Vivo',
      'categoria': 'TV Aberta',
      'badge': 'TV ABERTA',
      'nota': '9.1',
      'cor': '0xFF334155',
      'descricao': 'Jornalismo, esporte e programação aberta ao vivo.',
      'url': 'https://uol.com.br',
    },
    {
      'titulo': 'Pluto TV Cine Sucessos',
      'categoria': 'Filmes',
      'badge': 'DUBLADO • HD',
      'nota': '9.4',
      'cor': '0xFF4C1D95',
      'descricao': 'Grandes sucessos do cinema 24 horas por dia.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'Pluto TV Filmes Ação',
      'categoria': 'Filmes',
      'badge': 'DUBLADO • HD',
      'nota': '9.3',
      'cor': '0xFF831843',
      'descricao': 'Filmes de ação, aventura e adrenalina sem parar.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'Pluto TV Séries',
      'categoria': 'Séries',
      'badge': 'MARATONA 24H',
      'nota': '9.5',
      'cor': '0xFF78350F',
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
            if (mounted) {
              setState(() => carregandoVideo = false);
            }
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

  void abrirDetalhesModal(Map<String, String> item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141622),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE50914),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item['badge'] ?? 'AO VIVO',
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.star, color: Color(0xFFFFB800), size: 16),
                  const SizedBox(width: 4),
                  Text(
                    item['nota'] ?? '9.5',
                    style: const TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                item['titulo'] ?? '',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                item['descricao'] ?? '',
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE50914),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    abrirPlayer(item);
                  },
                  icon: const Icon(Icons.play_arrow_rounded, size: 28),
                  label: const Text(
                    'ASSISTIR AGORA',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void abrirPainelAdm() {
    final tituloCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String catEscolhida = 'Esportes';
    final opcoesCat = ['Esportes', 'TV Aberta', 'Filmes', 'Séries'];

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF141622),
              title: const Text('Painel ADM — Novo Canal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: tituloCtrl,
                      decoration: const InputDecoration(labelText: 'Nome do Canal / Filme'),
                    ),
                    const SizedBox(height: 12),

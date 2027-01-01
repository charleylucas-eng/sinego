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
        scaffoldBackgroundColor: const Color(0xFF0B0D14),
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
  String categoriaSelecionada = 'Esportes';
  String termoBusca = '';
  Map<String, String>? canalAtivo;
  WebViewController? webController;
  bool carregandoPlayer = false;

  final List<String> categorias = [
    'Inicio',
    'Esportes',
    'Filmes',
    'Series',
    'TV Aberta',
  ];

  final List<Map<String, String>> catalogo = [
    {
      'titulo': 'SportyNet Brasil — Futebol ao Vivo',
      'categoria': 'Esportes',
      'descricao': 'Futebol ao vivo 24h: Séries B e C, Bundesliga e Serie A Italiana.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'FIFA+ Futebol Mundial & Ao Vivo',
      'categoria': 'Esportes',
      'descricao': 'Transmissões oficiais FIFA, torneios mundiais e jogos clássicos 24h.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'Pluto TV Esportes & Lutas',
      'categoria': 'Esportes',
      'descricao': 'Canal exclusivo de esportes, lutas, automobilismo e campeonatos.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'Red Bull TV — Esportes ao Vivo',
      'categoria': 'Esportes',
      'descricao': 'Automobilismo, surfe, skate e eventos mundiais ao vivo.',
      'url': 'https://redbull.com',
    },
    {
      'titulo': 'CazéTV — Jogos ao Vivo',
      'categoria': 'Esportes',
      'descricao': 'Brasileirão, Copa do Brasil e ligas europeias ao vivo.',
      'url': 'https://youtube.com',
    },
    {
      'titulo': 'SBT ao Vivo',
      'categoria': 'TV Aberta',
      'descricao': 'Programação nacional ao vivo.',
      'url': 'https://sbt.com.br',
    },
    {
      'titulo': 'Pluto TV Filmes Ação',
      'categoria': 'Filmes',
      'descricao': 'Canal linear de filmes de ação.',
      'url': 'https://pluto.tv',
    },
    {
      'titulo': 'Pluto TV Séries',
      'categoria': 'Series',
      'descricao': 'Maratona de séries policiais e drama.',
      'url': 'https://pluto.tv',
    },
  ];

  void iniciarPlayer(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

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
              setState(() => carregandoPlayer = false);
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(item['url'] ?? 'https://pluto.tv'));

    setState(() {
      canalAtivo = item;
      webController = ctrl;
      carregandoPlayer = true;
    });
  }

  void fecharPlayer() {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    setState(() {
      canalAtivo = null;
      webController = null;
      carregandoPlayer = false;
    });
  }

  void abrirPainelAdm() {
    final tituloCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF141926),
          title: const Text('Adicionar Canal de Esporte'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Nome do Canal')),
              TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'URL (https://...)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (tituloCtrl.text.isEmpty || urlCtrl.text.isEmpty) return;
                setState(() {
                  catalogo.insert(0, {
                    'titulo': tituloCtrl.text.trim(),
                    'categoria': 'Esportes',
                    'descricao': 'Transmissão ao vivo',
                    'url': urlCtrl.text.trim(),
                  });
                });
                Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (canalAtivo != null && webController != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: fecharPlayer,
          ),
          title: Text(canalAtivo!['titulo'] ?? 'Ao Vivo', style: const TextStyle(fontSize: 16)),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: webController!),
            if (carregandoPlayer)
              const Center(child: CircularProgressIndicator(color: Color(0xFFE50914))),
          ],
        ),
      );
    }

    final lista = catalogo.where((item) {
      final cat = item['categoria'] ?? '';
      final tit = item['titulo'] ?? '';
      final bateCat = categoriaSelecionada == 'Inicio' ||
          cat.toLowerCase() == categoriaSelecionada.toLowerCase();
      final bateBusca = termoBusca.isEmpty ||
          tit.toLowerCase().contains(termoBusca.toLowerCase());
      return bateCat && bateBusca;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0D14),
        title: const Text('SineGo', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: abrirPainelAdm,
            child: const Text('Painel ADM', style: TextStyle(color: Colors.amber)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => termoBusca = v),
              decoration: InputDecoration(
                hintText: 'Buscar jogo ou canal...',
                filled: true,
                fillColor: const Color(0xFF141926),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: categorias.length,
              itemBuilder: (ctx, i) {
                final cat = categorias[i];
                final ativo = cat == categoriaSelecionada;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: ativo,
                    selectedColor: const Color(0xFFE50914),
                    onSelected: (val) => setState(() => categoriaSelecionada = cat),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.9,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: lista.length,
              itemBuilder: (ctx, i) {
                final item = lista[i];
                return InkWell(
                  onTap: () => iniciarPlayer(item),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141926),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.live_tv, size: 36, color: Colors.redAccent),
                        const SizedBox(height: 10),
                        Text(
                          item['titulo'] ?? '',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

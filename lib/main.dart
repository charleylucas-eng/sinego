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

class CanalItem {
  final String titulo;
  final String categoria;
  final String tag;
  final String descricao;
  final String url;

  CanalItem({
    required this.titulo,
    required this.categoria,
    required this.tag,
    required this.descricao,
    required this.url,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String categoriaSelecionada = 'Esportes';
  String termoBusca = '';

  final List<String> categorias = [
    'Inicio',
    'Esportes',
    'Filmes',
    'Series',
    'TV Aberta',
  ];

  final List<CanalItem> catalogo = [
    CanalItem(
      titulo: 'SportyNet Brasil — Futebol ao Vivo',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • 24h',
      descricao: 'Futebol ao vivo 24h: Séries B e C, Bundesliga e Serie A Italiana.',
      url: 'https://pluto.tv',
    ),
    CanalItem(
      titulo: 'FIFA+ Futebol Mundial & Ao Vivo',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • Grátis',
      descricao: 'Transmissões oficiais FIFA, torneios mundiais e jogos clássicos 24h.',
      url: 'https://pluto.tv',
    ),
    CanalItem(
      titulo: 'Pluto TV Esportes & Lutas',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • 24h',
      descricao: 'Canal exclusivo de esportes, lutas, automobilismo e campeonatos.',
      url: 'https://pluto.tv',
    ),
    CanalItem(
      titulo: 'Red Bull TV — Esportes ao Vivo',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • HD',
      descricao: 'Automobilismo, surfe, skate e eventos mundiais ao vivo.',
      url: 'https://redbull.com',
    ),
    CanalItem(
      titulo: 'CazéTV — Jogos ao Vivo',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • Grátis',
      descricao: 'Brasileirão, Copa do Brasil e ligas europeias ao vivo.',
      url: 'https://youtube.com',
    ),
    CanalItem(
      titulo: 'SBT ao Vivo',
      categoria: 'TV Aberta',
      tag: 'TV Aberta • Ao Vivo',
      descricao: 'Programação nacional ao vivo.',
      url: 'https://sbt.com.br',
    ),
    CanalItem(
      titulo: 'Pluto TV Filmes Ação',
      categoria: 'Filmes',
      tag: 'Filmes 24h',
      descricao: 'Canal linear de filmes de ação.',
      url: 'https://pluto.tv',
    ),
    CanalItem(
      titulo: 'Pluto TV Séries',
      categoria: 'Series',
      tag: 'Séries 24h',
      descricao: 'Maratona de séries policiais e drama.',
      url: 'https://pluto.tv',
    ),
  ];

  List<CanalItem> get itensFiltrados {
    return catalogo.where((item) {
      final bateCat = categoriaSelecionada == 'Inicio' ||
          item.categoria.toLowerCase() == categoriaSelecionada.toLowerCase();
      final bateBusca = termoBusca.isEmpty ||
          item.titulo.toLowerCase().contains(termoBusca.toLowerCase());
      return bateCat && bateBusca;
    }).toList();
  }

  void abrirDetalhes(CanalItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141926),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(item.descricao, style: const TextStyle(color: Colors.white70)),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => PlayerScreen(canal: item)),
                    );
                  },
                  child: const Text('ASSISTIR AGORA', style: TextStyle(color: Colors.white)),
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
    final urlCtrl = TextEditingController();
    String catNova = 'Esportes';

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFF141926),
          title: const Text('Adicionar Canal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Nome')),
              TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'URL')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () {
                if (tituloCtrl.text.isEmpty || urlCtrl.text.isEmpty) return;
                setState(() {
                  catalogo.insert(
                    0,
                    CanalItem(
                      titulo: tituloCtrl.text.trim(),
                      categoria: catNova,
                      tag: 'Ao Vivo',
                      descricao: 'Transmissão ao vivo',
                      url: urlCtrl.text.trim(),
                    ),
                  );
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
    final lista = itensFiltrados;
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
                hintText: 'Buscar canal...',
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
                  onTap: () => abrirDetalhes(item),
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
                          item.titulo,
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

class PlayerScreen extends StatefulWidget {

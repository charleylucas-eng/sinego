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
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFE50914),
          secondary: Color(0xFF22C55E),
        ),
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
      descricao: 'Futebol ao vivo 24h: Séries B e C, Bundesliga, Serie A Italiana e Copa do Nordeste.',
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
      descricao: 'Canal exclusivo de esportes, lutas, automobilismo e campeonatos internacionais.',
      url: 'https://pluto.tv',
    ),
    CanalItem(
      titulo: 'Red Bull TV — Esportes Radicais & Ao Vivo',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • HD',
      descricao: 'Eventos esportivos mundiais ao vivo em alta definição (automobilismo, surfe, skate).',
      url: 'https://redbull.com',
    ),
    CanalItem(
      titulo: 'CazéTV — Jogos e Campeonatos ao Vivo',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • Grátis',
      descricao: 'Brasileirão, Copa do Brasil, ligas europeias e transmissões ao vivo.',
      url: 'https://youtube.com',
    ),
    CanalItem(
      titulo: 'Grade Geral Esportes Pluto TV',
      categoria: 'Esportes',
      tag: 'Esportes Ao Vivo • Todos os Canais',
      descricao: 'Acesso direto à grade completa de canais esportivos ao vivo.',
      url: 'https://pluto.tv',
    ),
    CanalItem(
      titulo: 'SBT ao Vivo',
      categoria: 'TV Aberta',
      tag: 'TV Aberta • Ao Vivo',
      descricao: 'Programação nacional ao vivo, jornalismo e entretenimento.',
      url: 'https://sbt.com.br',
    ),
    CanalItem(
      titulo: 'Pluto TV Filmes Ação',
      categoria: 'Filmes',
      tag: 'Filmes 24h • Dublado',
      descricao: 'Canal linear de filmes de ação e aventura.',
      url: 'https://pluto.tv',
    ),
    CanalItem(
      titulo: 'Pluto TV Séries',
      categoria: 'Series',
      tag: 'Séries 24h • Dublado',
      descricao: 'Maratona de séries policiais, drama e comédia.',
      url: 'https://pluto.tv',
    ),
  ];

  List<CanalItem> get itensFiltrados {
    return catalogo.where((item) {
      final bateCategoria = categoriaSelecionada == 'Inicio' ||
          item.categoria.toLowerCase() == categoriaSelecionada.toLowerCase();
      final bateBusca = termoBusca.isEmpty ||
          item.titulo.toLowerCase().contains(termoBusca.toLowerCase()) ||
          item.descricao.toLowerCase().contains(termoBusca.toLowerCase());
      return bateCategoria && bateBusca;
    }).toList();
  }

  void _abrirDetalhes(CanalItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141926),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.titulo,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 6),
              Text(
                item.tag,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.amber),
              ),
              const SizedBox(height: 12),
              Text(
                item.descricao,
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
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlayerScreen(canal: item),
                      ),
                    );
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('ASSISTIR AGORA', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _abrirPainelAdm() {
    final tituloCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final urlCtrl = TextEditingController();
    String catNova = 'Esportes';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF141926),
              title: const Text('Painel ADM — Adicionar Canal'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: tituloCtrl,
                      decoration: const InputDecoration(labelText: 'Nome do Canal'),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: catNova,
                      dropdownColor: const Color(0xFF141926),
                      items: ['Esportes', 'TV Aberta', 'Filmes', 'Series']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (v) => setDialogState(() => catNova = v ?? 'Esportes'),
                      decoration: const InputDecoration(labelText: 'Categoria'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descCtrl,
                      decoration: const InputDecoration(labelText: 'Descrição'),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: urlCtrl,
                      decoration: const InputDecoration(labelText: 'URL da Transmissão (https://...)'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
                  onPressed: () {
                    if (tituloCtrl.text.trim().isEmpty || urlCtrl.text.trim().isEmpty) return;
                    setState(() {
                      catalogo.insert(
                        0,
                        CanalItem(
                          titulo: tituloCtrl.text.trim(),
                          categoria: catNova,
                          tag: '$catNova • Ao Vivo',
                          descricao: descCtrl.text.trim().isEmpty
                              ? 'Transmissão ao vivo'
                              : descCtrl.text.trim(),
                          url: urlCtrl.text.trim(),
                        ),
                      );
                    });
                    Navigator.pop(context);
                  },
                  child: const Text('Salvar', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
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
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.play_circle_fill, color: Color(0xFFE50914), size: 28),
            SizedBox(width: 8),

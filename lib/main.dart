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
    {'t': 'Pluto TV Esportes & Lutas', 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.8', 'u': 'https://pluto.tv'},
    {'t': 'SportyNet Brasil', 'c': 'Esportes', 'b': 'FUTEBOL 24H', 'n': '9.9', 'u': 'https://pluto.tv'},
    {'t': 'FIFA+ Futebol Mundial', 'c': 'Esportes', 'b': 'OFICIAL', 'n': '9.7', 'u': 'https://pluto.tv'},
    {'t': 'CazéTV ao Vivo', 'c': 'Esportes', 'b': 'GRÁTIS', 'n': '10.0', 'u': 'https://youtube.com'},
    {'t': 'Red Bull TV Esportes', 'c': 'Esportes', 'b': 'HD', 'n': '9.5', 'u': 'https://redbull.com'},
    {'t': 'Canal GOAT Esportes', 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.6', 'u': 'https://youtube.com'},
    {'t': 'SBT ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.2', 'u': 'https://sbt.com.br'},
    {'t': 'Band ao Vivo', 'c': 'TV Aberta', 'b': 'ABERTA', 'n': '9.1', 'u': 'https://uol.com.br'},
    {'t': 'Pluto TV Cine Sucessos', 'c': 'Filmes', 'b': 'DUBLADO', 'n': '9.4', 'u': 'https://pluto.tv'},
    {'t': 'Pluto TV Séries', 'c': 'Séries', 'b': '24H', 'n': '9.5', 'u': 'https://pluto.tv'},
  ];

  void play(Map<String, String> item) {
    SystemChrome.setPreferredOrientations([DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    final c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent('Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/126.0.0.0 Safari/537.36')
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (_) {
        if (mounted) setState(() => loading = false);
      }))
      ..loadRequest(Uri.parse(item['u'] ?? 'https://pluto.tv'));
    setState(() {
      tocando = item;
      webCtrl = c;
      loading = true;
    });
  }

  void stop() {
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp, DeviceOrientation.landscapeLeft, DeviceOrientation.landscapeRight]);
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
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'Nome')),
            TextField(controller: uCtrl, decoration: const InputDecoration(labelText: 'Link (https://...)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
            onPressed: () {
              if (tCtrl.text.isEmpty || uCtrl.text.isEmpty) return;
              setState(() => itens.insert(0, {'t': tCtrl.text.trim(), 'c': 'Esportes', 'b': 'AO VIVO', 'n': '9.9', 'u': uCtrl.text.trim()}));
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
          gradient: const LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF0E1018)]),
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
                  decoration: BoxDecoration(color: const Color(0xFFE50914), borderRadius: BorderRadius.circular(4)),
                  child: Text(item['b'] ?? 'HD', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                ),
                Text('★ ${item['n'] ?? '9.5'}', style: const TextStyle(fontSize: 11, color: Color(0xFFFFB800))),
              ],
            ),
            const Spacer(),
            Center(child: Icon(item['c'] == 'Esportes' ? Icons.sports_soccer : Icons.live_tv, size: 40, color: Colors.white70)),
            const Spacer(),
            Text(item['t'] ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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
        Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text(titulo, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold))),
        SizedBox(
          height: 175,
          child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), itemCount: list.length, itemBuilder: (_, i) => poster(list[i])),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (tocando != null && webCtrl != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(backgroundColor: Colors.black, leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: stop), title: Text(tocando!['t'] ?? '', style: const TextStyle(fontSize: 15))),
        body: Stack(children: [WebViewWidget(controller: webCtrl!), if (loading) const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))]),
      );
    }

    final top = itens.first;
    final catAtual = abas[aba];
    final filtrados = catAtual == 'Início' ? itens : itens.where((e) => e['c'] == catAtual).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF08090E),
        title: const Row(children: [Icon(Icons.play_circle_filled, color: Color(0xFFE50914), size: 26), SizedBox(width: 8), Text('SineGo', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22))]),
        actions: [TextButton(onPressed: abrirAdm, child: const Text('+ ADM', style: TextStyle(color: Color(0xFFFFB800), fontWeight: FontWeight.bold)))],
      ),
      body: aba == 0
          ? SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: const LinearGradient(colors: [Color(0xFF7F1D1D), Color(0xFF141622)])),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(top['t'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE50914)),
                          onPressed: () => play(top),
                          icon: const Icon(Icons.play_arrow, color: Colors.white),
                          label: const Text('ASSISTIR AO VIVO', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  ),
                  rowCat('⚽ Esportes ao Vivo', 'Esportes'),
                  rowCat('📺 TV Aberta', 'TV Aberta'),
                  rowCat('🎬 Filmes', 'Filmes'),
                  rowCat('🍿 Séries', 'Séries'),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12),
              itemCount: filtrados.length,
              itemBuilder: (_, i) => poster(filtrados[i]),
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: aba,
        onTap: (i) => setState(() => aba = i),
        backgroundColor: const Color(0xFF0E1018),
        selectedItemColor: const Color(0xFFE50914),
        unselectedItemColor: Colors.white54,
